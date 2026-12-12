<?php

require __DIR__ . '/assessment_attachments.php';
require_once __DIR__ . '/assessment_exemption_access.php';

portalEndpoint(['GET', 'POST'], function (PDO $db, array $user, string $method): array {
    if ($method === 'GET') {
        $id = portalId($_GET['id'] ?? null);
        $query = $db->prepare(
            'SELECT f.original_name, f.mime_type, f.contents
             FROM assessment_attachments f
             JOIN assessments a ON a.id = f.assessment_id
             LEFT JOIN assessment_attempts at ON at.id = f.attempt_id
             WHERE f.id = ? AND (
               (? = 1 AND a.teacher_id = ?) OR
               (? = 1 AND (
                 (f.attempt_id IS NOT NULL AND at.student_id = ?) OR
                 (f.attempt_id IS NULL AND EXISTS (
                   SELECT 1 FROM assessment_attempts sa
                   JOIN class_enrollments e ON e.class_id = sa.class_id AND e.student_id = sa.student_id AND e.status = 1
                   WHERE sa.assessment_id = a.id AND sa.student_id = ?
                 ))
               ))
             )'
        );
        $query->execute([$id, (int) ($user['role'] === 'Admin'), $user['id'], (int) ($user['role'] === 'Student'), $user['id'], $user['id']]);
        $file = $query->fetch();
        if (!$file) {
            throw new RuntimeException('Attachment not found.', 404);
        }

        header('Content-Type: ' . $file['mime_type']);
        header("Content-Disposition: attachment; filename*=UTF-8''" . rawurlencode($file['original_name']));
        header('X-Content-Type-Options: nosniff');
        echo $file['contents'];
        exit;
    }

    if ($user['role'] !== 'Student') {
        throw new RuntimeException('Only the student taking the assessment can upload an answer file.', 403);
    }
    $id = portalId($_POST['id'] ?? null);
    $attemptId = portalId($_POST['attempt_id'] ?? null);
    $questionId = portalId($_POST['question_id'] ?? null);

    $db->beginTransaction();
    $query = $db->prepare(
        "SELECT at.id, at.assessment_id, at.class_id, at.student_id, at.status,
                at.deadline_at, at.exemption_token_id, at.visibility_locked_at,
                a.end_at, a.closed_at
         FROM assessment_attempts at JOIN assessments a ON a.id = at.assessment_id
         JOIN assessment_questions q ON q.assessment_id = a.id
         JOIN class_enrollments e ON e.class_id = at.class_id AND e.student_id = at.student_id AND e.status = 1
         WHERE at.id = ? AND at.student_id = ? AND q.id = ? AND q.question_type = 'essay'
         FOR UPDATE"
    );
    $query->execute([$attemptId, $user['id'], $questionId]);
    $attempt = $query->fetch();
    if (!$attempt) {
        throw new RuntimeException('The essay question is unavailable.', 404);
    }
    $existing = $db->prepare(
        'SELECT id, question_id, original_name AS name, received_after_deadline
         FROM assessment_attachments WHERE id = ? AND attempt_id = ? AND question_id = ?'
    );
    $existing->execute([$id, $attemptId, $questionId]);
    if ($saved = $existing->fetch()) {
        $db->commit();
        return ['attachment' => $saved];
    }

    $zone = new DateTimeZone('Asia/Manila');
    $now = new DateTimeImmutable('now', $zone);
    $late = $attempt['status'] !== 'InProgress' || $now >= new DateTimeImmutable($attempt['deadline_at'], $zone);
    if (!$late) {
        $access = resolveAssessmentAttemptAccess($db, $attempt, $user['id'], $zone);
        $late = $access['closed'] || $now >= $access['end'];
    }
    if ($late && ($_POST['recovery'] ?? '') !== '1') {
        throw new RuntimeException('The attempt has ended. Send the attachment for teacher review.', 409);
    }
    if (!$late && $attempt['visibility_locked_at'] !== null) {
        throw new RuntimeException('Your attempt is locked. Ask your teacher to unlock it.', 423);
    }

    [$name, $type, $contents] = assessmentFile($_FILES['file'] ?? []);
    $remove = $db->prepare(
        'DELETE FROM assessment_attachments WHERE attempt_id = ? AND question_id = ? AND received_after_deadline = ?'
    );
    $remove->execute([$attemptId, $questionId, (int) $late]);
    $insert = $db->prepare(
        'INSERT INTO assessment_attachments
          (id, assessment_id, attempt_id, question_id, original_name, mime_type, contents, received_after_deadline)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
    );
    $insert->execute([$id, $attempt['assessment_id'], $attemptId, $questionId, $name, $type, $contents, (int) $late]);
    $db->commit();
    return ['attachment' => ['id' => $id, 'question_id' => $questionId, 'name' => $name, 'received_after_deadline' => $late]];
});
