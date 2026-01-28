<?php
namespace App\Controllers;

class DashboardController {
    public function index() {
        session_start();
        if (!isset($_SESSION['user_id'])) {
            header('Location: /ControlPeaje/public/');
            exit;
        }
        
        $pageTitle = "Panel";
        require_once __DIR__ . '/../views/panel/index.php';
    }
}
