<?php

require __DIR__ . '/portal_api.php';
require_once __DIR__ . '/grade_assessment.php';
require_once __DIR__ . '/activity_log.php';

portalEndpoint(['POST'], function (PDO $db, array $user): array {
    if ($user['role'] !== 'Admin') {
        throw new RuntimeException('Only the assessment teacher can grade essays.', 403);
    }
    $data = portalJson();
    $attemptId = portalId($data['attempt_id'] ?? null);
    $scores = $data['scores'] ?? null;
    if (!is_array($scores) || !$scores || count($scores) > 100) {
        throw new RuntimeException('Enter at least one essay score.', 400);
    }

    $db->beginTransaction();
    $query = $db->prepare(
        "SELECT at.assessment_id, a.scoring, a.uniform_points, a.title
         FROM assessment_attempts at
         JOIN assessments a ON a.id = at.assessment_id
         JOIN classes c ON c.id = at.class_id
         WHERE at.id = ? AND at.status = 'Submitted' AND a.teacher_id = ? AND c.teacher_id = ?
         FOR UPDATE"
    );
    $query->execute([$attemptId, $user['id'], $user['id']]);
    $attempt = $query->fetch();
    if (!$attempt) {
        throw new RuntimeException('Submitted assessment not found.', 404);
    }
    $query = $db->prepare(
        'SELECT q.id, q.question_type, q.correct_answer, q.points, ans.response
         FROM assessment_questions q
         LEFT JOIN attempt_answers ans ON ans.question_id = q.id AND ans.attempt_id = ?
         WHERE q.assessment_id = ?'
    );
    $query->execute([$attemptId, $attempt['assessment_id']]);
    $questions = $query->fetchAll();
    $essays = [];
    foreach ($questions as $question) {
        if ($question['question_type'] === 'essay') {
            $essays[$question['id']] = $attempt['scoring'] === 'uniform' ? (int) $attempt['uniform_points'] : (int) $question['points'];
        }
    }

    $save = $db->prepare(
        'INSERT INTO assessment_essay_scores (attempt_id, question_id, points) VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE points = ?'
    );
    foreach ($scores as $id => $points) {
        if (!isset($essays[$id]) || !is_int($points) || $points < 0 || $points > $essays[$id]) {
            throw new RuntimeException('Each essay score must be a whole number within the question’s point limit.', 400);
        }
        $save->execute([$attemptId, $id, $points, $points]);
    }
    $grade = gradeAssessmentAnswers($questions, $attempt['scoring'], $attempt['uniform_points'], assessmentEssayScores($db, $attemptId));
    $update = $db->prepare('UPDATE assessment_attempts SET score = ?, total_points = ?, correct_count = ? WHERE id = ?');
    $update->execute([$grade['score'], $grade['total'], $grade['correct_count'], $attemptId]);
    recordActivity($db, $user['id'], 'Graded assessment essays', $attempt['title'] . ' | Attempt ID: ' . $attemptId);
    $db->commit();

    return ['message' => 'Essay scores saved.', 'pending_grading' => $grade['score'] === null];
});
