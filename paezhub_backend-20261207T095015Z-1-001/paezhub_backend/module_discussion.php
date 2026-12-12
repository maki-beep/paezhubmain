<?php

require __DIR__ . '/portal_api.php';

portalEndpoint(['GET', 'POST'], function (PDO $db, array $user, string $method): array {
    $data = $method === 'POST' ? portalJson() : $_GET;
    $moduleId = portalId($data['module_id'] ?? null);
    $classId = portalId($data['class_id'] ?? null);

    if ($method === 'POST') {
        $db->beginTransaction();
    }
    $access = $db->prepare(
        'SELECT m.teacher_id, c.teacher_id AS class_teacher, mc.visible, c.archived_at,
                EXISTS(SELECT 1 FROM class_enrollments e
                       WHERE e.class_id = c.id AND e.student_id = ? AND e.status = 1) AS enrolled
         FROM module_classes mc JOIN modules m ON m.id = mc.module_id JOIN classes c ON c.id = mc.class_id
         WHERE mc.module_id = ? AND mc.class_id = ?' . ($method === 'POST' ? ' FOR UPDATE' : '')
    );
    $access->execute([$user['id'], $moduleId, $classId]);
    $module = $access->fetch();
    $teacher = $module && $user['role'] === 'Admin' &&
        $user['id'] === $module['teacher_id'] && $user['id'] === $module['class_teacher'];
    if (!$module || (!$teacher && !($user['role'] === 'Student' && $module['enrolled'] && $module['visible']))) {
        throw new RuntimeException('Module not found.', 404);
    }

    if ($method === 'POST') {
        $id = portalId($data['id'] ?? null);
        $kind = $data['kind'] ?? null;
        $body = is_string($data['body'] ?? null) ? trim($data['body']) : '';
        if (!in_array($kind, ['notice', 'comment'], true) || $body === '' || mb_strlen($body) > 2000) {
            throw new RuntimeException('Enter a message of up to 2,000 characters.', 400);
        }
        if ($kind === 'notice' && !$teacher) {
            throw new RuntimeException('Only the module teacher can post notices.', 403);
        }

        $existing = $db->prepare('SELECT module_id, class_id, author_id, kind, body FROM module_posts WHERE id = ?');
        $existing->execute([$id]);
        $previous = $existing->fetch();
        if ($previous) {
            if (array_values($previous) !== [$moduleId, $classId, $user['id'], $kind, $body]) {
                throw new RuntimeException('That post ID was already used.', 409);
            }
        } else {
            if ($module['archived_at'] !== null) {
                throw new RuntimeException('This class is read-only.', 409);
            }
            $insert = $db->prepare('INSERT INTO module_posts (id, module_id, class_id, author_id, kind, body) VALUES (?, ?, ?, ?, ?, ?)');
            $insert->execute([$id, $moduleId, $classId, $user['id'], $kind, $body]);
        }
        $db->commit();
    }

    $query = $db->prepare(
        "SELECT p.id, p.kind, p.body, UNIX_TIMESTAMP(p.created_at) AS created_at,
                CONCAT_WS(' ', NULLIF(u.first_name, ''), NULLIF(u.last_name, '')) AS author
         FROM module_posts p JOIN users u ON u.id = p.author_id
         WHERE p.module_id = ? AND p.class_id = ?
         ORDER BY p.created_at, p.id"
    );
    $query->execute([$moduleId, $classId]);
    $writable = $module['archived_at'] === null;
    return ['posts' => $query->fetchAll(), 'can_comment' => $writable, 'can_post_notice' => $teacher && $writable];
});
