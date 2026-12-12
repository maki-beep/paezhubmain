<?php

require __DIR__ . '/portal_api.php';
require_once __DIR__ . '/activity_log.php';

portalEndpoint(['POST'], function (PDO $db, array $user): array {
    $input = portalJson();
    $id = portalId($input['enrollment_id'] ?? null);
    $action = $input['action'] ?? null;
    if (!in_array($action, ['approve', 'reject'], true)) {
        throw new RuntimeException('Choose Approve or Reject.', 400);
    }
    if (!in_array($user['role'], ['Admin', 'Superadmin'], true)) {
        throw new RuntimeException('Only staff can review join requests.', 403);
    }

    $db->beginTransaction();
    $query = $db->prepare(
        "SELECT e.status, e.student_id, c.id AS class_id, c.subject, c.teacher_id, c.archived_at
         FROM class_enrollments e JOIN classes c ON c.id = e.class_id
         WHERE e.id = ? FOR UPDATE"
    );
    $query->execute([$id]);
    $request = $query->fetch();
    if (!$request || ($user['role'] === 'Admin' && $request['teacher_id'] !== $user['id'])) {
        throw new RuntimeException('Join request not found.', 404);
    }
    $next = $action === 'approve' ? 1 : 2;
    $previous = (int) $request['status'];
    if ($previous !== $next) {
        if ($request['archived_at'] !== null || $previous !== 0) {
            throw new RuntimeException('This request can no longer be changed.', 409);
        }
        $update = $db->prepare('UPDATE class_enrollments SET status = ? WHERE id = ?');
        $update->execute([$next, $id]);
        recordActivity($db, $user['id'], $next === 1 ? 'Approved class enrollment' : 'Rejected class enrollment',
            $request['subject'] . ' | Student ID: ' . $request['student_id']);
    }
    $count = $db->prepare('SELECT COUNT(*) FROM class_enrollments WHERE class_id = ? AND status = 1');
    $count->execute([$request['class_id']]);
    $enrolled = (int) $count->fetchColumn();
    $db->commit();
    return [
        'message' => $next === 1 ? 'Join request approved.' : 'Join request rejected.',
        'enrolled_count' => $enrolled,
    ];
});
