<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

require_once __DIR__ . '/../db_config.php';

// Preflight
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit();
}

try {
    if ($_SERVER['REQUEST_METHOD'] === 'GET') {
        $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        if ($userId <= 0) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'user_id is required']);
            exit();
        }

        $stmt = $pdo->prepare('SELECT student_number, user_id, thesis, approved FROM students WHERE user_id = ? ORDER BY student_number DESC LIMIT 1');
        $stmt->execute([$userId]);
        $row = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$row) {
            echo json_encode(['success' => true, 'exists' => false, 'data' => null]);
            exit();
        }

        $row['approved'] = (bool)$row['approved'];
        echo json_encode(['success' => true, 'exists' => true, 'data' => $row]);
        exit();
    }

    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $raw = file_get_contents('php://input');
        $data = json_decode($raw, true);
        if (!is_array($data)) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Invalid JSON body']);
            exit();
        }

        $userId = isset($data['user_id']) ? (int)$data['user_id'] : 0;
        $thesis = isset($data['thesis']) ? trim((string)$data['thesis']) : '';
        $approved = isset($data['approved']) ? (bool)$data['approved'] : false;

        if ($userId <= 0 || $thesis === '') {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'user_id and thesis are required']);
            exit();
        }

        // NOTE: If your schema requires student_number (primary key) and it is not
        // auto-increment, we fallback to use user_id as student_number so insert succeeds.
        $studentNumber = $userId;

        // Try upsert using student_number as PK
        $sql = 'INSERT INTO students (student_number, user_id, thesis, approved)
                VALUES (?, ?, ?, ?)
                ON DUPLICATE KEY UPDATE thesis = VALUES(thesis), approved = VALUES(approved), user_id = VALUES(user_id)';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$studentNumber, $userId, $thesis, $approved ? 1 : 0]);

        echo json_encode(['success' => true, 'message' => 'Student saved', 'student_number' => $studentNumber]);
        exit();
    }

    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Server error']);
}


