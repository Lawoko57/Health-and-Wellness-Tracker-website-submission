<?php
declare(strict_types=1);

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/auth.php';

$manifestPath = __DIR__ . '/react-dist/manifest.json';
$manifestContents = is_file($manifestPath) ? file_get_contents($manifestPath) : false;
$manifest = $manifestContents === false ? null : json_decode($manifestContents, true);
$entry = is_array($manifest) ? ($manifest['src/main.jsx'] ?? null) : null;

if (!is_array($entry) || empty($entry['file'])) {
    http_response_code(503);
    exit('The React frontend has not been built. Run npm install and npm run build in this folder.');
}

$assetBase = APP_BASE . '/react-dist/';
$escape = static fn(string $value): string => htmlspecialchars($value, ENT_QUOTES, 'UTF-8');
?>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#2f855a">
  <title>Wellnest — Health and Wellness Tracker</title>
  <link rel="stylesheet" href="<?= $escape(APP_BASE) ?>/style.css">
  <?php foreach (($entry['css'] ?? []) as $stylesheet): ?>
    <link rel="stylesheet" href="<?= $escape($assetBase . $stylesheet) ?>">
  <?php endforeach; ?>
</head>
<body>
  <div id="root" data-app-base="<?= $escape(APP_BASE) ?>"></div>
  <script type="module" src="<?= $escape($assetBase . $entry['file']) ?>"></script>
</body>
</html>