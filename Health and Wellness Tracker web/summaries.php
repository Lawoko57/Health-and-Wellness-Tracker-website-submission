<?php
declare(strict_types=1);

/**
 * Recomputes all domain summaries for a student within a term.
 * Called after every check-in.
 */
function recomputeSummaries(PDO $pdo, int $studentId, int $termId): void
{
    $inds = [];
    foreach ($pdo->query("SELECT indicator_id, indicator_code, target_value FROM indicators") as $r) {
        $inds[$r['indicator_code']] = $r;
    }

    $fetch = function (string $code) use ($pdo, $studentId, $termId, $inds): array {
        if (!isset($inds[$code])) return [];
        $stmt = $pdo->prepare(
            "SELECT value FROM indicator_values
             WHERE student_id = ? AND term_id = ? AND indicator_id = ?
             ORDER BY period_label ASC"
        );
        $stmt->execute([$studentId, $termId, (int)$inds[$code]['indicator_id']]);
        return array_map(fn($r) => (float)$r['value'], $stmt->fetchAll());
    };

    $avg = fn(array $a) => $a ? array_sum($a) / count($a) : null;

    // ---- MOOD ----
    $mood = $fetch('MOOD');
    $avgMood = $avg($mood);
    $lowDays = count(array_filter($mood, fn($v) => $v < 6));
    $dominant = $avgMood === null ? null
        : ($avgMood >= 7 ? 'Positive' : ($avgMood >= 5 ? 'Neutral' : 'Low'));
    $pdo->prepare(
        "INSERT INTO mood_summary
            (student_id, term_id, entries_count, average_mood_score, dominant_mood, low_mood_days, trend)
         VALUES (?,?,?,?,?,?,?)
         ON DUPLICATE KEY UPDATE
            entries_count=VALUES(entries_count), average_mood_score=VALUES(average_mood_score),
            dominant_mood=VALUES(dominant_mood), low_mood_days=VALUES(low_mood_days),
            trend=VALUES(trend), updated_at=NOW()"
    )->execute([$studentId, $termId, count($mood), $avgMood, $dominant, $lowDays,
                trendOf($mood, true)]);

    // ---- FITNESS (from ACTIVITY) ----
    $act = $fetch('ACTIVITY');
    $activeMinutes = (int)array_sum($act);
    $workouts = count(array_filter($act, fn($v) => $v >= 30));
    $pdo->prepare(
        "INSERT INTO fitness_summary
            (student_id, term_id, total_steps, total_active_minutes, calories_burned, workouts_logged, average_daily_steps)
         VALUES (?,?,?,?,?,?,?)
         ON DUPLICATE KEY UPDATE
            total_active_minutes=VALUES(total_active_minutes), calories_burned=VALUES(calories_burned),
            workouts_logged=VALUES(workouts_logged), updated_at=NOW()"
    )->execute([$studentId, $termId, 0, $activeMinutes, round($activeMinutes * 4.0, 2), $workouts, null]);

    // ---- SLEEP ----
    $sleep = $fetch('SLEEP');
    $avgSleep = $avg($sleep);
    $nightsBelow = count(array_filter($sleep, fn($v) => $v < 8));
    $quality = $avgSleep === null ? null : min(10, round($avgSleep / 8 * 10, 2));
    $pdo->prepare(
        "INSERT INTO sleep_summary
            (student_id, term_id, average_sleep_hours, nights_below_target, sleep_quality_score)
         VALUES (?,?,?,?,?)
         ON DUPLICATE KEY UPDATE
            average_sleep_hours=VALUES(average_sleep_hours),
            nights_below_target=VALUES(nights_below_target),
            sleep_quality_score=VALUES(sleep_quality_score), updated_at=NOW()"
    )->execute([$studentId, $termId, $avgSleep, $nightsBelow, $quality]);

    // ---- NUTRITION ----
    $nut = $fetch('NUTRITION');
    $junkDays = count(array_filter($nut, fn($v) => $v < 6));
    $pdo->prepare(
        "INSERT INTO nutrition_summary
            (student_id, term_id, meals_logged, junk_food_days)
         VALUES (?,?,?,?)
         ON DUPLICATE KEY UPDATE
            meals_logged=VALUES(meals_logged), junk_food_days=VALUES(junk_food_days), updated_at=NOW()"
    )->execute([$studentId, $termId, count($nut), $junkDays]);

    // ---- STRESS ----
    $stress = $fetch('STRESS');
    $avgStress = $avg($stress);
    $highDays = count(array_filter($stress, fn($v) => $v > 4));
    $risk = 'None';
    if ($avgStress !== null) {
        if ($avgStress > 7)      $risk = 'High';
        elseif ($avgStress > 5)  $risk = 'Moderate';
        elseif ($avgStress > 3)  $risk = 'Low';
    }
    $pdo->prepare(
        "INSERT INTO stress_summary
            (student_id, term_id, average_stress_level, high_stress_days, risk_flag)
         VALUES (?,?,?,?,?)
         ON DUPLICATE KEY UPDATE
            average_stress_level=VALUES(average_stress_level),
            high_stress_days=VALUES(high_stress_days),
            risk_flag=VALUES(risk_flag), updated_at=NOW()"
    )->execute([$studentId, $termId, $avgStress, $highDays, $risk]);
}

/** Compares the mean of the first vs last half of a value series. */
function trendOf(array $series, bool $higherIsBetter = true): string
{
    $n = count($series);
    if ($n < 4) return 'Stable';
    $half  = intdiv($n, 2);
    $first = array_sum(array_slice($series, 0, $half)) / $half;
    $last  = array_sum(array_slice($series, $n - $half)) / $half;
    $diff  = $last - $first;
    if (abs($diff) < 0.5) return 'Stable';
    $improving = $higherIsBetter ? $diff > 0 : $diff < 0;
    return $improving ? 'Improving' : 'Declining';
}