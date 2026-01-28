<?php
use App\Controllers\AuthController;
use App\Controllers\DashboardController;
use App\Controllers\UsersController;
use App\Controllers\WorkersController;
use App\Controllers\IncomeController;
use App\Controllers\ExpensesController;
use App\Controllers\CashController;
use App\Controllers\ReportsController;

require_once __DIR__ . '/../app/config/Database.php';
require_once __DIR__ . '/../app/models/User.php';
require_once __DIR__ . '/../app/dao/UserDAO.php';
require_once __DIR__ . '/../app/controllers/AuthController.php';
require_once __DIR__ . '/../app/controllers/DashboardController.php';
require_once __DIR__ . '/../app/controllers/UsersController.php';
require_once __DIR__ . '/../app/controllers/WorkersController.php';
require_once __DIR__ . '/../app/controllers/IncomeController.php';
require_once __DIR__ . '/../app/controllers/ExpensesController.php';
require_once __DIR__ . '/../app/controllers/CashController.php';
require_once __DIR__ . '/../app/controllers/ReportsController.php';

// Define Base URL dynamically
$scriptName = dirname($_SERVER['SCRIPT_NAME']);
// Normalize slashes to forward slashes
$scriptName = str_replace('\\', '/', $scriptName);
// Helper constant
define('BASE_URL', $scriptName);

// Simple Router
$requestUri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
// Remove the base path from the URI to get the route
// using str_ireplace for case-insensitive replacement (safer on Windows)
if (stripos($requestUri, $scriptName) === 0) {
    $uri = substr($requestUri, strlen($scriptName));
} else {
    $uri = $requestUri;
}

// Normalize URI (remove trailing slash unless it's just /)
if ($uri !== '/' && substr($uri, -1) === '/') {
    $uri = rtrim($uri, '/');
}

// Debug (Uncomment if needed)
// echo "URI: " . $uri; exit;

if ($uri === '/' || $uri === '/index.php' || $uri === '/login') {
    $controller = new AuthController();
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        $controller->login();
    } else {
        $controller->index();
    }
} elseif ($uri === '/dashboard') {
    $controller = new DashboardController();
    $controller->index();
} elseif ($uri === '/users') {
    $controller = new UsersController();
    $controller->index();
} elseif ($uri === '/workers') {
    $controller = new WorkersController();
    $controller->index();
} elseif ($uri === '/income') {
    $controller = new IncomeController();
    $controller->index();
} elseif ($uri === '/expenses') {
    $controller = new ExpensesController();
    $controller->index();
} elseif ($uri === '/cash') {
    $controller = new CashController();
    $controller->index();
} elseif ($uri === '/reports') {
    $controller = new ReportsController();
    $controller->index();
} elseif ($uri === '/logout') {
    $controller = new AuthController();
    $controller->logout();
} else {
    // 404 Fallback
    echo "<div style='font-family:sans-serif; text-align:center; padding:50px;'>";
    echo "<h1>404 - Página no encontrada</h1>";
    echo "<p>La página que buscas no existe.</p>";
    echo "<p><strong>Info:</strong> la URI solicitada fue <code>$uri</code></p>";
    echo "<a href='" . BASE_URL . "/'>Ir al inicio</a>";
    echo "</div>";
}
