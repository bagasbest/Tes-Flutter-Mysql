<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

require_once __DIR__ . '/../db_config.php';

// Preflight (CORS) handling for browsers
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204); // No Content
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit();
}

$raw = file_get_contents('php://input');
$data = json_decode($raw, true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Invalid JSON body']);
    exit();
}

$username = isset($data['username']) ? trim((string)$data['username']) : '';
$password = isset($data['password']) ? trim((string)$data['password']) : '';

if ($username === '' || $password === '') {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Username and password are required']);
    exit();
}

try {
    $stmt = $pdo->prepare('SELECT * FROM users WHERE username = ? LIMIT 1');
    $stmt->execute([$username]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user) {
        http_response_code(401);
        echo json_encode(['success' => false, 'message' => 'Username atau password salah']);
        exit();
    }

    $stored = (string)$user['password'];
    $valid = false;
    $shouldRehashToBcrypt = false;

    if (strpos($stored, '$2y$') === 0) {
        // Sudah bcrypt: gunakan password_verify
        $valid = password_verify($password, $stored);
    } else {
        // Masih plaintext: bandingkan apa adanya, dan tandai untuk migrasi ke bcrypt
        $valid = ($password === $stored);
        $shouldRehashToBcrypt = $valid;
    }

    if ($valid) {
        // Migrasi: jika tadinya plaintext dan cocok, simpan ulang sebagai bcrypt
        if ($shouldRehashToBcrypt) {
            try {
                $newHash = password_hash($password, PASSWORD_BCRYPT);
                $upd = $pdo->prepare('UPDATE users SET password = ? WHERE id = ?');
                $upd->execute([$newHash, $user['id']]);
                $user['password'] = $newHash;
            } catch (Throwable $e) {
                // Abaikan kegagalan migrasi; tetap izinkan login
            }
        }

        unset($user['password']);
        echo json_encode(['success' => true, 'message' => 'Login berhasil', 'user' => $user]);
    } else {
        http_response_code(401);
        echo json_encode(['success' => false, 'message' => 'Username atau password salah']);
    }
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Terjadi kesalahan saat login']);
}