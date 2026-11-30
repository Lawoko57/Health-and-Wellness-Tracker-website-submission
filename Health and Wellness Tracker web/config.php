<?php
declare(strict_types=1);

define('APP_NAME', 'Wellnest');
$appBase = str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? ''));
define('APP_BASE', $appBase === '/' || $appBase === '.' ? '' : rtrim($appBase, '/'));

define('DB_HOST', getenv('HWT_DB_HOST') ?: '127.0.0.1');
define('DB_NAME', getenv('HWT_DB_NAME') ?: 'health_wellness_tracker_app');
define('DB_USER', getenv('HWT_DB_USER') ?: 'root');
define('DB_PASS', getenv('HWT_DB_PASSWORD') ?: '');