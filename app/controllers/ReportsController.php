<?php
namespace App\Controllers;

class ReportsController {
    public function index() {
        session_start();
        if (!isset($_SESSION['user_id'])) {
            header('Location: ' . BASE_URL . '/login');
            exit;
        }
        
        $pageTitle = "Reportes Mensuales";
        require_once __DIR__ . '/../views/reportes/index.php';
    }
}
