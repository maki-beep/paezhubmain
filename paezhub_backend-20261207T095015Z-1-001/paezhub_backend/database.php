<?php

function connectDatabase(): PDO
{
    $password = getenv('PAEZ_DB_PASSWORD');

    if ($password === false || $password === '') {
        throw new RuntimeException('Database password is not configured.');
    }

    $host = getenv('PAEZ_DB_HOST') ?: '127.0.0.1';
    $port = getenv('PAEZ_DB_PORT') ?: '3306';
    $name = getenv('PAEZ_DB_NAME') ?: 'paez_hub_mysql';
    $user = getenv('PAEZ_DB_USER') ?: 'paez_app';

    $options = [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ];
    $certificate = getenv('PAEZ_DB_SSL_CA');
    if ($certificate) {
        $options[PDO::MYSQL_ATTR_SSL_CA] = $certificate;
        $options[PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT] = true;
    }

    return new PDO(
        "mysql:host=$host;port=$port;dbname=$name;charset=utf8mb4",
        $user,
        $password,
        $options
    );
}
