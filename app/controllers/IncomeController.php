<?php
namespace App\Controllers;

class IncomeController {
    public function index() {
        session_start();
        if (!isset($_SESSION['user_id'])) {
            header('Location: ' . BASE_URL . '/login');
            exit;
        }
        
        $pageTitle = "Control diario de Ingresos";
        require_once __DIR__ . '/../views/ingresos/index.php';
    }
}
