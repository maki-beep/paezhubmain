<?php

require_once __DIR__ . '/portal_api.php';

function assessmentFile(array $file): array
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK ||
        !is_uploaded_file($file['tmp_name'] ?? '')) {
        throw new RuntimeException('The upload failed. Choose a file of up to 2 MB.', 400);
    }
    $name = mb_strcut(str_replace(['\\', '/'], '_', $file['name']), 0, 240, 'UTF-8');
    $name = preg_replace('/[\x00-\x1f\x7f]/u', '', $name);
    $extension = strtolower(pathinfo($name ?? '', PATHINFO_EXTENSION));
    $types = [
        'pdf' => 'application/pdf', 'png' => 'image/png', 'jpg' => 'image/jpeg',
        'jpeg' => 'image/jpeg', 'txt' => 'text/plain', 'csv' => 'text/csv',
        'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'pptx' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    ];
    if (!isset($types[$extension]) || $file['size'] < 1 || $file['size'] > 2 * 1024 * 1024) {
        throw new RuntimeException('Choose a PDF, image, Office document, or text file of up to 2 MB.', 400);
    }
    $contents = file_get_contents($file['tmp_name']);
    if ($contents === false) {
        throw new RuntimeException('Could not read the uploaded file.', 400);
    }
    return [$name, $types[$extension], $contents];
}

function assessmentAttachments(PDO $db, string $assessmentId, ?string $attemptId = null): array
{
    $query = $db->prepare(
        'SELECT id, question_id, original_name AS name, received_after_deadline
         FROM assessment_attachments
         WHERE assessment_id = ? AND attempt_id <=> ?
         ORDER BY received_after_deadline, id'
    );
    $query->execute([$assessmentId, $attemptId]);
    return $query->fetchAll();
}

function saveAssessmentReferences(PDO $db, string $assessmentId, array $questions, array $remove, array $files): void
{
    $questionIds = array_column($questions, 'id');
    $references = assessmentAttachments($db, $assessmentId);
    $delete = $db->prepare('DELETE FROM assessment_attachments WHERE id = ?');
    foreach ($references as $reference) {
        $scope = $reference['question_id'] ?? 'assessment';
        if (in_array($scope, $remove, true) || isset($files[$scope]) ||
            ($scope !== 'assessment' && !in_array($scope, $questionIds, true))) {
            $delete->execute([$reference['id']]);
        }
    }
    $insert = $db->prepare(
        'INSERT INTO assessment_attachments (id, assessment_id, question_id, original_name, mime_type, contents)
         VALUES (UUID(), ?, ?, ?, ?, ?)'
    );
    foreach ($files as $scope => $file) {
        if ($scope !== 'assessment' && !in_array($scope, $questionIds, true)) {
            throw new RuntimeException('A reference file does not match a question.', 400);
        }
        $insert->execute([$assessmentId, $scope === 'assessment' ? null : $scope, ...$file]);
    }
}
