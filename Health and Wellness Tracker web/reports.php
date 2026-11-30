<?php
declare(strict_types=1);

if (($_GET['download'] ?? '') !== '1') {
    require __DIR__ . '/index.php';
    exit;
}

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/auth.php';

$user = require_role('Administrator', 'Wellness Officer', 'Head Teacher', 'Board Member');
$aggregateOnly = in_array($user['role'], ['Head Teacher', 'Board Member'], true);
if ($aggregateOnly) {
    $rows = $pdo->query(
        'SELECT i.domain, iv.period_label, COUNT(*) AS entry_count,
                COUNT(DISTINCT iv.student_id) AS student_count
         FROM indicator_values iv
         JOIN indicators i ON i.indicator_id = iv.indicator_id
         GROUP BY i.domain, iv.period_label
         ORDER BY iv.period_label DESC, i.domain'
    );
    $filename = 'wellness-summary-' . date('Y-m-d') . '.csv';
    $headers = ['Domain', 'Period', 'Entries', 'Students represented'];
} else {
    $rows = $pdo->query(
        'SELECT s.admission_no, s.full_name, i.indicator_name, i.domain,
                iv.period_label, iv.value, iv.captured_at
         FROM indicator_values iv
         JOIN students s ON s.student_id = iv.student_id
         JOIN indicators i ON i.indicator_id = iv.indicator_id
         ORDER BY iv.captured_at DESC'
    );
    $filename = 'wellness-records-' . date('Y-m-d') . '.csv';
    $headers = ['Admission number', 'Student', 'Indicator', 'Domain', 'Period', 'Value', 'Captured at'];
}

header('Content-Type: text/csv; charset=utf-8');
header('Content-Disposition: attachment; filename="' . $filename . '"');
header('Cache-Control: no-store');
$output = fopen('php://output', 'w');
if ($output === false) {
    throw new RuntimeException('Unable to create the report download.');
}
fputcsv($output, $headers);
while ($row = $rows->fetch(PDO::FETCH_NUM)) {
    $safeRow = array_map(static function ($value): string {
        $cell = (string) ($value ?? '');
        return preg_match('/^[\x00-\x20]*[=+\-@]/', $cell) ? "'" . $cell : $cell;
    }, $row);
    fputcsv($output, $safeRow);
}
fclose($output);
