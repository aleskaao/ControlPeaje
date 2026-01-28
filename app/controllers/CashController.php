<?php
namespace App\Controllers;

class CashController {
    public function index() {
        session_start();
        if (!isset($_SESSION['user_id'])) {
            header('Location: ' . BASE_URL . '/login');
            exit;
        }
        
        $pageTitle = "Caja";
        require_once __DIR__ . '/../views/caja/index.php';
    }
}
