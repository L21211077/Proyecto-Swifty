<?php
class Database {
    private $conn;

    public function getConnectionSettings() {
        $environment = strtolower(trim(getenv('APP_ENV') ?: 'development'));
        $host = trim(getenv('DB_HOST') ?: 'localhost');
        $port = trim(getenv('DB_PORT') ?: '3306');
        $database = trim(getenv('DB_NAME') ?: 'swift_invoice_db');
        $username = getenv('DB_USER');
        $password = getenv('DB_PASSWORD');
        $sslCa = getenv('DB_SSL_CA');
        if ($username !== false) {
            $username = trim($username);
        }
        if ($sslCa !== false) {
            $sslCa = trim($sslCa);
        }

        if ($username === false || $username === '') {
            if ($environment === 'production') {
                throw new RuntimeException('DB_USER debe configurarse en producción.');
            }
            $username = 'root';
        }

        if ($password === false || $password === '') {
            if ($environment === 'production') {
                throw new RuntimeException('DB_PASSWORD debe configurarse en producción.');
            }
            $password = '';
        }

        if ($sslCa === false || $sslCa === '') {
            if ($environment === 'production') {
                throw new RuntimeException('DB_SSL_CA debe configurarse en producción.');
            }
            $sslCa = null;
        } elseif (!is_file($sslCa) || !is_readable($sslCa)) {
            throw new RuntimeException('DB_SSL_CA debe apuntar a un certificado CA legible.');
        }

        return [
            'host' => $host,
            'port' => $port,
            'database' => $database,
            'username' => $username,
            'password' => $password,
            'ssl_ca' => $sslCa
        ];
    }

    public function connect() {
        if ($this->conn instanceof PDO) {
            return $this->conn;
        }

        $settings = $this->getConnectionSettings();
        $dsn = sprintf(
            'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
            $settings['host'],
            $settings['port'],
            $settings['database']
        );

        $options = [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
            PDO::ATTR_STRINGIFY_FETCHES => false
        ];

        if ($settings['ssl_ca'] !== null) {
            $options[Pdo\Mysql::ATTR_SSL_CA] = $settings['ssl_ca'];
            $options[Pdo\Mysql::ATTR_SSL_VERIFY_SERVER_CERT] = true;
        }

        $this->conn = new PDO($dsn, $settings['username'], $settings['password'], $options);

        return $this->conn;
    }
}
