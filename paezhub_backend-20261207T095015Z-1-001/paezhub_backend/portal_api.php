<?php

require_once __DIR__ . '/database.php';

function portalUser(PDO $db): array
{
    session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
    session_start();
    $id = $_SESSION['user_id'] ?? null;
    $version = $_SESSION['session_version'] ?? null;
    session_write_close();

    $query = $db->prepare(
        'SELECT id, role, session_version FROM users
         WHERE id = ? AND suspended_at IS NULL AND deleted_at IS NULL'
    );
    $query->execute([$id]);
    $user = $query->fetch();
    if (!$user || $version === null || (int) $version !== (int) $user['session_version']) {
        throw new RuntimeException('Please sign in again.', 401);
    }
    $expectedUser = $_SERVER["HTTP_X_PAEZ_USER"] ?? null;
    if ($expectedUser !== null && $expectedUser !== $user["id"]) {
        throw new RuntimeException("Sign in to the account that saved this action.", 401);
    }
    return $user;
}

function portalId($value): string
{
    if (!is_string($value) ||
        !preg_match('/^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$/iD', $value)) {
        throw new RuntimeException('Invalid record ID.', 400);
    }
    return strtolower($value);
}

function portalJson(): array
{
    $data = json_decode(file_get_contents('php://input'), true);
    if (!is_array($data)) {
        throw new RuntimeException('Invalid request.', 400);
    }
    return $data;
}

function portalEndpoint(array $methods, callable $handler): void
{
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: private, no-store');
    $db = null;
    try {
        $method = $_SERVER['REQUEST_METHOD'];
        if (!in_array($method, $methods, true)) {
            header('Allow: ' . implode(', ', $methods));
            throw new RuntimeException('Method not allowed.', 405);
        }
        $db = connectDatabase();
        echo json_encode($handler($db, portalUser($db), $method), JSON_THROW_ON_ERROR);
    } catch (Throwable $error) {
        if ($db && $db->inTransaction()) {
            $db->rollBack();
        }
        $status = (int) $error->getCode();
        if ($error instanceof PDOException || $status < 400 || $status > 499) {
            error_log($error->getMessage());
            $status = 500;
        }
        http_response_code($status);
        echo json_encode(['error' => $status === 500 ? 'The hub could not complete the request.' : $error->getMessage()]);
    }
}
