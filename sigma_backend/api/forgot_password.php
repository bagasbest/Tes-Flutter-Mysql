<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit();
}

require_once __DIR__ . '/../db_config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit();
}

$raw = file_get_contents('php://input');
$data = json_decode($raw, true);

$email = is_array($data) && isset($data['email']) ? trim((string)$data['email']) : '';
$newPassword = is_array($data) && isset($data['new_password']) ? (string)$data['new_password'] : '';

if ($email === '' || $newPassword === '') {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Email dan password baru wajib diisi']);
    exit();
}

try {
    // Pastikan email ada di tabel users
    $stmt = $pdo->prepare('SELECT id FROM users WHERE email = ? LIMIT 1');
    $stmt->execute([$email]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$user) {
        http_response_code(404);
        echo json_encode(['success' => false, 'message' => 'Email tidak ditemukan']);
        exit();
    }

    // Hash bcrypt
    $hash = password_hash($newPassword, PASSWORD_BCRYPT);

    // Update password
    $upd = $pdo->prepare('UPDATE users SET password = ? WHERE id = ?');
    $upd->execute([$hash, $user['id']]);

    echo json_encode(['success' => true, 'message' => 'Password berhasil diperbarui']);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Gagal memperbarui password']);
}
