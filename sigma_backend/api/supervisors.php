<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit();
}

require_once __DIR__ . '/../db_config.php';

$search = isset($_GET['search']) ? trim($_GET['search']) : '';
$majorId = isset($_GET['major_id']) ? trim($_GET['major_id']) : '';
$programId = isset($_GET['program_id']) ? trim($_GET['program_id']) : '';
$expertise = isset($_GET['expertise']) ? trim($_GET['expertise']) : '';

try {
    $sql = "SELECT 
                l.user_id AS lecturer_id,
                l.employee_number AS nik,
                l.kuota_bimbingan AS max_quota,
                l.expertise,
                u.name,
                u.email,
                sp.title AS study_program,
                m.title AS major
            FROM lecturers l
            INNER JOIN users u ON u.id = l.user_id
            INNER JOIN study_programs sp ON sp.id = l.study_program_id
            INNER JOIN majors m ON m.id = sp.major_id
            WHERE 1=1";

    $params = [];

    if ($search !== '') {
        $sql .= " AND (u.name LIKE ? OR l.employee_number LIKE ?)";
        $like = "%$search%";
        $params[] = $like;
        $params[] = $like;
    }
    if ($majorId !== '') {
        $sql .= " AND m.id = ?";
        $params[] = $majorId;
    }
    if ($programId !== '') {
        $sql .= " AND sp.id = ?";
        $params[] = $programId;
    }
    if ($expertise !== '') {
        $sql .= " AND l.expertise LIKE ?";
        $params[] = "%$expertise%";
    }

    $sql .= " ORDER BY u.name ASC";

    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Tambahkan nilai default untuk clients
    $data = array_map(function ($r) {
        return [
            'lecturer_id' => (int)$r['lecturer_id'],
            'nik' => $r['nik'],
            'name' => $r['name'],
            'jurusan' => $r['major'],
            'prodi' => $r['study_program'],
            'expertise' => $r['expertise'],
            'students' => 0, // jika nanti ada tabel relasi mahasiswa pembimbing, bisa dihitung
            'max' => (int)$r['max_quota'],
            'email' => $r['email'],
        ];
    }, $rows);

    echo json_encode(['success' => true, 'data' => $data]);
} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Gagal mengambil data dosen']);
}
