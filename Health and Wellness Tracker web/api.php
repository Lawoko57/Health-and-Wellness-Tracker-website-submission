<?php
declare(strict_types=1);

session_start([
    'cookie_httponly' => true,
    'cookie_samesite' => 'Lax',
    'use_strict_mode' => true,
]);

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/summaries.php';

function json_response(array $payload, int $status = 200): never
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($payload, JSON_THROW_ON_ERROR);
    exit;
}

function request_data(): array
{
    $data = json_decode(file_get_contents('php://input') ?: '{}', true);
    return is_array($data) ? $data : [];
}

function require_user(): array
{
    if (!isset($_SESSION['user'])) {
        json_response(['error' => 'Please sign in to continue.'], 401);
    }
    return $_SESSION['user'];
}

function require_csrf(): void
{
    $data = request_data();
    $token = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? ($data['csrf_token'] ?? '');
    if (!is_string($token) || !hash_equals($_SESSION['csrf_token'] ?? '', $token)) {
        json_response(['error' => 'Your session has expired. Refresh the page and try again.'], 419);
    }
}

function current_term(PDO $db): ?array
{
    $query = $db->query(
        'SELECT term_id, academic_year, term_name, start_date, end_date
         FROM terms WHERE is_current = 1 ORDER BY term_id DESC LIMIT 1'
    );
    $term = $query->fetch();
    return $term ?: null;
}

function require_active_student(PDO $db, array $user): int
{
    $studentId = (int) ($user['linked_id'] ?? 0);
    if ($studentId <= 0) {
        json_response(['error' => 'No student profile is linked to this account.'], 403);
    }

    $stmt = $db->prepare('SELECT is_active FROM students WHERE student_id = ?');
    $stmt->execute([$studentId]);
    if (!(bool) $stmt->fetchColumn()) {
        json_response(['error' => 'This student profile is not active.'], 403);
    }

    return $studentId;
}

function dashboard_data(PDO $db, array $user): array
{
    if ($user['role'] === 'Student') {
        $studentId = require_active_student($db, $user);
        $stmt = $db->prepare(
            'SELECT iv.value, iv.period_label, iv.captured_at, i.indicator_code, i.indicator_name, i.domain, i.unit
             FROM indicator_values iv JOIN indicators i ON i.indicator_id = iv.indicator_id
             WHERE iv.student_id = ? ORDER BY iv.captured_at DESC LIMIT 40'
        );
        $stmt->execute([$studentId]);
        $values = $stmt->fetchAll();
        $today = date('Y-m-d');
        $stmt = $db->prepare('SELECT COUNT(*) FROM indicator_values WHERE student_id = ? AND period_label = ?');
        $stmt->execute([$studentId, $today]);
        $checkedInToday = (int) $stmt->fetchColumn() > 0;
        $stmt = $db->prepare(
            'SELECT a.alert_id, a.message, a.severity, a.raised_at, a.is_acknowledged, i.indicator_name
             FROM alerts a JOIN indicators i ON i.indicator_id = a.indicator_id
             WHERE a.student_id = ? ORDER BY a.raised_at DESC LIMIT 8'
        );
        $stmt->execute([$studentId]);
        $alerts = $stmt->fetchAll();
        $term = current_term($db);
        $summaries = [];
        foreach ([
            'mood_summary' => 'mood',
            'sleep_summary' => 'sleep',
            'fitness_summary' => 'fitness',
            'nutrition_summary' => 'nutrition',
            'stress_summary' => 'stress',
        ] as $table => $key) {
            $summaries[$key] = null;
            if ($term !== null) {
                $summary = $db->prepare("SELECT * FROM {$table} WHERE student_id = ? AND term_id = ?");
                $summary->execute([$studentId, (int) $term['term_id']]);
                $summaries[$key] = $summary->fetch() ?: null;
            }
        }
        $stmt = $db->prepare(
            "SELECT iv.period_label, i.indicator_code, iv.value
             FROM indicator_values iv
             JOIN indicators i ON i.indicator_id = iv.indicator_id
             WHERE iv.student_id = ? AND i.indicator_code IN ('MOOD', 'STRESS')
               AND iv.captured_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
             ORDER BY iv.period_label ASC LIMIT 60"
        );
        $stmt->execute([$studentId]);

        return [
            'user' => $user,
            'term' => $term,
            'values' => $values,
            'checked_in_today' => $checkedInToday,
            'alerts' => $alerts,
            'summaries' => $summaries,
            'trend' => $stmt->fetchAll(),
            'counsellors' => $db->query('SELECT full_name, speciality, phone FROM counsellors WHERE is_active = 1 ORDER BY counsellor_id')->fetchAll(),
        ];
    }

    if ($user['role'] === 'Counsellor') {
        $counsellorId = (int) ($user['linked_id'] ?? 0);
        if ($counsellorId <= 0) {
            json_response(['error' => 'No counsellor profile is linked to this account.'], 403);
        }
        $stmt = $db->prepare(
            'SELECT cs.sessions_attended, cs.sessions_missed, cs.outcome,
                    s.full_name, s.school_level, t.academic_year, t.term_name,
                    st.risk_flag, st.average_stress_level
             FROM counselling_summary cs
             JOIN students s ON s.student_id = cs.student_id
             LEFT JOIN terms t ON t.term_id = cs.term_id
             LEFT JOIN stress_summary st
                    ON st.student_id = cs.student_id AND st.term_id = cs.term_id
             WHERE cs.counsellor_id = ? AND s.consent_share = 1
             ORDER BY cs.term_id DESC, s.full_name'
        );
        $stmt->execute([$counsellorId]);
        return [
            'user' => $user,
            'term' => current_term($db),
            'caseload' => $stmt->fetchAll(),
        ];
    }

    $stats = $db->query(
        'SELECT
            (SELECT COUNT(*) FROM students WHERE is_active = 1) AS students,
            (SELECT COUNT(*) FROM (
                SELECT student_id, period_label FROM indicator_values
                WHERE captured_at >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
                GROUP BY student_id, period_label
             ) AS recent_checkins) AS checkins,
            (SELECT COUNT(*) FROM alerts WHERE is_acknowledged = 0) AS open_alerts,
            (SELECT COUNT(*) FROM counsellors WHERE is_active = 1) AS counsellors'
    )->fetch();
    $aggregateOnly = in_array($user['role'], ['Head Teacher', 'Board Member'], true);
    if ($aggregateOnly) {
        $recent = $db->query(
            'SELECT i.domain, iv.period_label, COUNT(*) AS records,
                    COUNT(DISTINCT iv.student_id) AS students
             FROM indicator_values iv JOIN indicators i ON i.indicator_id = iv.indicator_id
             GROUP BY i.domain, iv.period_label ORDER BY iv.period_label DESC LIMIT 30'
        )->fetchAll();
        $alerts = $db->query(
            'SELECT a.alert_id, a.message, a.severity, a.raised_at, a.is_acknowledged,
                    i.indicator_name, NULL AS full_name
             FROM alerts a JOIN indicators i ON i.indicator_id = a.indicator_id
             ORDER BY a.is_acknowledged ASC, a.raised_at DESC LIMIT 12'
        )->fetchAll();
        $alerts = [];
    } else {
        $consentFilter = $user['role'] === 'Counsellor' ? ' WHERE s.consent_share = 1' : '';
        $recent = $db->query(
            'SELECT iv.value, iv.period_label, iv.captured_at, i.indicator_code, i.indicator_name, i.domain, s.full_name
             FROM indicator_values iv
             JOIN indicators i ON i.indicator_id = iv.indicator_id
             JOIN students s ON s.student_id = iv.student_id' . $consentFilter . '
             ORDER BY iv.captured_at DESC LIMIT 30'
        )->fetchAll();
        $alerts = $db->query(
            'SELECT a.alert_id, a.message, a.severity, a.raised_at, a.is_acknowledged,
                    i.indicator_name, s.full_name
             FROM alerts a JOIN indicators i ON i.indicator_id = a.indicator_id
             LEFT JOIN students s ON s.student_id = a.student_id
             WHERE a.is_acknowledged = 0' .
             ($user['role'] === 'Counsellor' ? ' AND s.consent_share = 1' : '') . '
             ORDER BY a.is_acknowledged ASC, a.raised_at DESC LIMIT 12'
        )->fetchAll();
    }

    $staffSummary = null;
    if (!$aggregateOnly && in_array($user['role'], ['Administrator', 'Wellness Officer'], true)) {
        $term = current_term($db);
        $staffSummary = [
            'term' => $term,
            'average_mood' => null,
            'average_stress' => null,
            'checkins_today' => 0,
            'at_risk' => [],
        ];
        if ($term !== null) {
            $termId = (int) $term['term_id'];
            $stmt = $db->prepare('SELECT ROUND(AVG(average_mood_score), 2) FROM mood_summary WHERE term_id = ?');
            $stmt->execute([$termId]);
            $staffSummary['average_mood'] = $stmt->fetchColumn();
            $stmt = $db->prepare('SELECT ROUND(AVG(average_stress_level), 2) FROM stress_summary WHERE term_id = ?');
            $stmt->execute([$termId]);
            $staffSummary['average_stress'] = $stmt->fetchColumn();
            $stmt = $db->prepare(
                "SELECT s.full_name, st.average_stress_level, st.risk_flag, st.high_stress_days
                 FROM stress_summary st
                 JOIN students s ON s.student_id = st.student_id
                 WHERE st.term_id = ? AND st.risk_flag IN ('Moderate', 'High')
                 ORDER BY st.average_stress_level DESC"
            );
            $stmt->execute([$termId]);
            $staffSummary['at_risk'] = $stmt->fetchAll();
        }
        $stmt = $db->prepare('SELECT COUNT(DISTINCT student_id) FROM indicator_values WHERE period_label = ?');
        $stmt->execute([date('Y-m-d')]);
        $staffSummary['checkins_today'] = (int) $stmt->fetchColumn();
    }

    return [
        'user' => $user,
        'term' => current_term($db),
        'stats' => $stats,
        'values' => $recent,
        'alerts' => $alerts,
        'staff_summary' => $staffSummary,
        'counsellors' => $db->query('SELECT full_name, speciality, phone FROM counsellors WHERE is_active = 1 ORDER BY counsellor_id')->fetchAll(),
    ];
}

try {
    $action = $_GET['action'] ?? '';

    if ($action === 'bootstrap') {
        if (!isset($_SESSION['csrf_token'])) {
            $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
        }
        json_response([
            'csrf_token' => $_SESSION['csrf_token'],
            'user' => $_SESSION['user'] ?? null,
        ]);
    }

    $db = $pdo;

    if ($action === 'register' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        if (isset($_SESSION['user'])) {
            json_response(['error' => 'Log out before creating a new student account.'], 409);
        }
        require_csrf();
        $input = request_data();
        $text = static function (array $data, string $key): string {
            $value = $data[$key] ?? '';
            return is_string($value) ? trim($value) : '';
        };

        $username = $text($input, 'username');
        $fullName = $text($input, 'full_name');
        $email = $text($input, 'email');
        $gender = $text($input, 'gender');
        $schoolLevel = $text($input, 'school_level');
        $dateOfBirth = $text($input, 'date_of_birth');
        $password = $input['password'] ?? null;
        $passwordConfirmation = $input['password_confirmation'] ?? null;

        if (strlen($username) < 3 || strlen($username) > 50 ||
            !preg_match('/\A[a-zA-Z0-9._-]+\z/', $username)) {
            json_response(['error' => 'Username must be 3–50 characters using letters, numbers, dots, underscores or hyphens.'], 422);
        }
        if ($fullName === '' || strlen($fullName) > 100) {
            json_response(['error' => 'Enter your full name (up to 100 characters).'], 422);
        }
        if (strlen($email) > 120 || filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
            json_response(['error' => 'Enter a valid email address.'], 422);
        }
        if (!in_array($gender, ['Male', 'Female', 'Other'], true)) {
            json_response(['error' => 'Choose a valid gender option.'], 422);
        }
        if (!in_array($schoolLevel, ['Nursery', 'Primary', 'Secondary', 'Tertiary'], true)) {
            json_response(['error' => 'Choose a valid school level.'], 422);
        }
        if ($dateOfBirth !== '') {
            $birthDate = DateTimeImmutable::createFromFormat('!Y-m-d', $dateOfBirth);
            if (!$birthDate || $birthDate->format('Y-m-d') !== $dateOfBirth ||
                $birthDate > new DateTimeImmutable('today')) {
                json_response(['error' => 'Enter a valid date of birth.'], 422);
            }
        } else {
            $dateOfBirth = null;
        }
        if (!is_string($password) || strlen($password) < 12 || strlen($password) > 255) {
            json_response(['error' => 'Password must be at least 12 characters.'], 422);
        }
        if (!is_string($passwordConfirmation) || !hash_equals($password, $passwordConfirmation)) {
            json_response(['error' => 'Passwords do not match.'], 422);
        }

        $stmt = $db->prepare('SELECT username FROM users WHERE username = ? LIMIT 1');
        $stmt->execute([$username]);
        if ($stmt->fetchColumn()) {
            json_response(['error' => 'That username is already in use.'], 409);
        }
        $stmt = $db->prepare('SELECT student_id FROM students WHERE email = ? LIMIT 1');
        $stmt->execute([$email]);
        if ($stmt->fetch()) {
            json_response(['error' => 'That email address is already registered.'], 409);
        }

        try {
            $db->beginTransaction();
            $db->prepare(
                'INSERT INTO students (full_name, gender, date_of_birth, email, school_level)
                 VALUES (?, ?, ?, ?, ?)'
            )->execute([$fullName, $gender, $dateOfBirth, $email, $schoolLevel]);
            $studentId = (int) $db->lastInsertId();

            $db->prepare(
                'INSERT INTO users (username, password_hash, full_name, role, linked_id)
                 VALUES (?, ?, ?, "Student", ?)'
            )->execute([$username, password_hash($password, PASSWORD_DEFAULT), $fullName, $studentId]);
            $userId = (int) $db->lastInsertId();
            $db->prepare(
                "INSERT INTO audit_log (user_id, action, table_affected, record_id, details)
                 VALUES (?, 'INSERT', 'students', ?, 'Student self-registration')"
            )->execute([$userId, (string) $studentId]);

            session_regenerate_id(true);
            $_SESSION['user'] = [
                'user_id' => $userId,
                'username' => $username,
                'full_name' => $fullName,
                'role' => 'Student',
                'linked_id' => $studentId,
            ];
            $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
            $db->commit();
        } catch (Throwable $exception) {
            if ($db->inTransaction()) {
                $db->rollBack();
            }
            if ($exception instanceof PDOException && (string) $exception->getCode() === '23000') {
                json_response(['error' => 'That username or email address is already registered.'], 409);
            }
            throw $exception;
        }

        json_response([
            'user' => $_SESSION['user'],
            'csrf_token' => $_SESSION['csrf_token'],
        ], 201);
    }

    if ($action === 'login' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        require_csrf();
        $input = request_data();
        $username = trim((string) ($input['username'] ?? ''));
        $password = (string) ($input['password'] ?? '');
        $stmt = $db->prepare(
            'SELECT user_id, username, password_hash, full_name, role, linked_id, is_active FROM users WHERE username = ? LIMIT 1'
        );
        $stmt->execute([$username]);
        $account = $stmt->fetch();
        if (!$account || !$account['is_active'] || !password_verify($password, $account['password_hash'])) {
            json_response(['error' => 'The username or password is incorrect.'], 422);
        }
        session_regenerate_id(true);
        $_SESSION['user'] = [
            'user_id' => (int) $account['user_id'],
            'username' => $account['username'],
            'full_name' => $account['full_name'],
            'role' => $account['role'],
            'linked_id' => $account['linked_id'] === null ? null : (int) $account['linked_id'],
        ];
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
        $db->prepare('UPDATE users SET last_login = NOW() WHERE user_id = ?')->execute([$account['user_id']]);
        json_response(['user' => $_SESSION['user'], 'csrf_token' => $_SESSION['csrf_token']]);
    }

    if ($action === 'logout' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        require_csrf();
        $_SESSION = [];
        session_destroy();
        json_response(['ok' => true]);
    }

    $user = require_user();

    if ($action === 'dashboard' && $_SERVER['REQUEST_METHOD'] === 'GET') {
        json_response(dashboard_data($db, $user));
    }

    if ($action === 'checkin-data' && $_SERVER['REQUEST_METHOD'] === 'GET') {
        if ($user['role'] !== 'Student') {
            json_response(['error' => 'Only student accounts can submit a personal check-in.'], 403);
        }
        $studentId = require_active_student($db, $user);
        $period = (string) ($_GET['period'] ?? date('Y-m-d'));
        $parsedPeriod = DateTimeImmutable::createFromFormat('!Y-m-d', $period);
        if (!$parsedPeriod || $parsedPeriod->format('Y-m-d') !== $period ||
            $parsedPeriod > new DateTimeImmutable('today')) {
            json_response(['error' => 'Choose a valid date no later than today.'], 422);
        }

        $indicators = $db->query(
            "SELECT indicator_id, indicator_code, indicator_name, unit, target_value
             FROM indicators WHERE frequency = 'Daily' ORDER BY indicator_id"
        )->fetchAll();
        $stmt = $db->prepare(
            'SELECT indicator_id, value FROM indicator_values
             WHERE student_id = ? AND period_label = ?'
        );
        $stmt->execute([$studentId, $period]);
        $values = [];
        foreach ($stmt->fetchAll() as $row) {
            $values[(int) $row['indicator_id']] = (float) $row['value'];
        }

        json_response([
            'period' => $period,
            'term' => current_term($db),
            'indicators' => $indicators,
            'values' => $values,
        ]);
    }

    if ($action === 'checkin' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        if ($user['role'] !== 'Student') {
            json_response(['error' => 'Only student accounts can submit a personal check-in.'], 403);
        }
        $studentId = require_active_student($db, $user);
        require_csrf();
        $input = request_data();
        $period = (string) ($input['period'] ?? date('Y-m-d'));
        $parsedPeriod = DateTimeImmutable::createFromFormat('!Y-m-d', $period);
        if (!$parsedPeriod || $parsedPeriod->format('Y-m-d') !== $period ||
            $parsedPeriod > new DateTimeImmutable('today')) {
            json_response(['error' => 'Invalid date.'], 422);
        }

        $values = $input['values'] ?? [];
        if (!is_array($values)) {
            json_response(['error' => 'Invalid check-in values.'], 422);
        }

        $indicators = $db->query(
            "SELECT indicator_id, indicator_code, indicator_name, target_value
             FROM indicators WHERE frequency = 'Daily' ORDER BY indicator_id"
        )->fetchAll();
        $validatedValues = [];
        $errors = [];
        foreach ($indicators as $indicator) {
            $indicatorId = (int) $indicator['indicator_id'];
            if (!array_key_exists((string) $indicatorId, $values) &&
                !array_key_exists($indicatorId, $values)) {
                continue;
            }
            $rawValue = array_key_exists($indicatorId, $values)
                ? $values[$indicatorId]
                : $values[(string) $indicatorId];
            if ($rawValue === '') {
                continue;
            }
            if (!is_scalar($rawValue) || !is_numeric((string) $rawValue)) {
                $errors[] = 'Enter a valid value for ' . $indicator['indicator_name'] . '.';
                continue;
            }

            $value = (float) $rawValue;
            $minimum = in_array($indicator['indicator_code'], ['MOOD', 'STRESS'], true) ? 1 : 0;
            $maximum = match ($indicator['indicator_code']) {
                'SLEEP' => 14,
                'ACTIVITY' => 300,
                default => 10,
            };
            $step = match ($indicator['indicator_code']) {
                'SLEEP' => 0.5,
                'ACTIVITY' => 1,
                default => 0.1,
            };
            if (!is_finite($value) || $value < $minimum || $value > $maximum ||
                abs(($value / $step) - round($value / $step)) > 1e-8) {
                $errors[] = 'The value for ' . $indicator['indicator_name'] . ' is outside the allowed range.';
                continue;
            }
            $validatedValues[$indicatorId] = $value;
        }
        if (!$validatedValues && !$errors) {
            $errors[] = 'Enter at least one wellness value before saving.';
        }
        if ($errors) {
            json_response(['error' => implode(' ', $errors)], 422);
        }

        $term = current_term($db);
        try {
            $db->beginTransaction();
            $upsert = $db->prepare(
                'INSERT INTO indicator_values
                    (indicator_id, student_id, term_id, period_label, value, variance_from_target)
                 VALUES (?, ?, ?, ?, ?, ?)
                 ON DUPLICATE KEY UPDATE
                    value = VALUES(value),
                    variance_from_target = VALUES(variance_from_target),
                    captured_at = NOW(), updated_at = NOW()'
            );
            $stressIndicatorId = null;
            $stressValue = null;
            foreach ($indicators as $indicator) {
                $indicatorId = (int) $indicator['indicator_id'];
                if (!array_key_exists($indicatorId, $validatedValues)) {
                    continue;
                }
                $value = $validatedValues[$indicatorId];
                $target = $indicator['target_value'] !== null ? (float) $indicator['target_value'] : null;
                $upsert->execute([
                    $indicatorId,
                    $studentId,
                    $term['term_id'] ?? null,
                    $period,
                    $value,
                    $target !== null ? $value - $target : null,
                ]);
                if ($indicator['indicator_code'] === 'STRESS') {
                    $stressIndicatorId = $indicatorId;
                    $stressValue = $value;
                }
            }

            if ($stressIndicatorId !== null && $stressValue !== null && $stressValue >= 7) {
                $message = 'High stress level recorded (score ' . number_format($stressValue, 1) . '/10)';
                $stmt = $db->prepare(
                    'SELECT 1 FROM alerts
                     WHERE student_id = ? AND indicator_id = ?
                       AND is_acknowledged = 0 AND DATE(raised_at) = CURDATE() LIMIT 1'
                );
                $stmt->execute([$studentId, $stressIndicatorId]);
                if (!$stmt->fetchColumn()) {
                    $db->prepare(
                        "INSERT INTO alerts
                            (indicator_id, student_id, threshold_value, condition_type, severity, message, raised_at)
                         VALUES (?, ?, 7, 'Above', 'Critical', ?, NOW())"
                    )->execute([$stressIndicatorId, $studentId, $message]);
                }
            }

            if ($term !== null) {
                recomputeSummaries($db, $studentId, (int) $term['term_id']);
            }
            $db->prepare(
                'INSERT INTO audit_log (user_id, action, table_affected, record_id, details)
                 VALUES (?, "UPSERT", "indicator_values", ?, "Student wellness check-in")'
            )->execute([(int) $user['user_id'], (string) $studentId]);
            $db->commit();
        } catch (Throwable $exception) {
            if ($db->inTransaction()) {
                $db->rollBack();
            }
            error_log('Wellnest check-in failed: ' . $exception->getMessage());
            json_response(['error' => 'Could not save your check-in. Please try again.'], 500);
        }
        json_response(['ok' => true, 'message' => 'Your check-in has been saved.']);
    }

    if ($action === 'acknowledge' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        if (!in_array($user['role'], ['Administrator', 'Wellness Officer'], true)) {
            json_response(['error' => 'Your role cannot acknowledge alerts.'], 403);
        }
        require_csrf();
        $input = request_data();
        $alertId = filter_var($input['alert_id'] ?? null, FILTER_VALIDATE_INT);
        if (!$alertId) {
            json_response(['error' => 'Choose a valid alert.'], 422);
        }
        $stmt = $db->prepare('UPDATE alerts SET is_acknowledged = 1, updated_at = NOW() WHERE alert_id = ?');
        $stmt->execute([$alertId]);
        if ($stmt->rowCount() === 0) {
            json_response(['error' => 'This alert is unavailable or has already been acknowledged.'], 404);
        }
        $db->prepare(
            'INSERT INTO audit_log (user_id, action, table_affected, record_id, details)
             VALUES (?, "UPDATE", "alerts", ?, "Alert acknowledged")'
        )->execute([$user['user_id'], (string) $alertId]);
        json_response(['ok' => true]);
    }

    if ($action === 'export' && $_SERVER['REQUEST_METHOD'] === 'GET') {
        if (!in_array($user['role'], ['Administrator', 'Wellness Officer', 'Head Teacher', 'Board Member'], true)) {
            json_response(['error' => 'Your role cannot export institutional reports.'], 403);
        }
        $aggregateOnly = in_array($user['role'], ['Head Teacher', 'Board Member'], true);
        $stmt = $db->query($aggregateOnly
            ? 'SELECT i.domain, iv.period_label, COUNT(*) AS records, ROUND(AVG(iv.value), 2) AS average_value
               FROM indicator_values iv JOIN indicators i ON i.indicator_id = iv.indicator_id
               GROUP BY i.domain, iv.period_label ORDER BY iv.period_label DESC'
            : 'SELECT s.admission_no, s.full_name, i.indicator_name, i.domain, iv.period_label, iv.value, iv.captured_at
               FROM indicator_values iv JOIN students s ON s.student_id = iv.student_id
               JOIN indicators i ON i.indicator_id = iv.indicator_id ORDER BY iv.captured_at DESC');
        header('Content-Type: text/csv; charset=utf-8');
        header('Content-Disposition: attachment; filename="wellness-report-' . date('Y-m-d') . '.csv"');
        header('Cache-Control: no-store');
        $output = fopen('php://output', 'w');
        if ($output === false) {
            throw new RuntimeException('Unable to create the report download.');
        }
        fputcsv($output, $aggregateOnly
            ? ['Domain', 'Period', 'Records', 'Average value']
            : ['Admission number', 'Student', 'Indicator', 'Domain', 'Period', 'Value', 'Captured at']);
        while ($row = $stmt->fetch()) {
            fputcsv($output, $row);
        }
        fclose($output);
        exit;
    }

    json_response(['error' => 'The requested action is not available.'], 404);
} catch (PDOException $exception) {
    error_log('HWT database error: ' . $exception->getMessage());
    json_response(['error' => 'The database is unavailable. Import database.sql and verify your MySQL settings in config.php.'], 503);
} catch (Throwable $exception) {
    error_log('HWT application error: ' . $exception->getMessage());
    json_response(['error' => 'The request could not be completed. Please try again.'], 500);
}
