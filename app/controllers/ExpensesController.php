<?php
namespace App\Controllers;

class ExpensesController {
    public function index() {
        session_start();
        if (!isset($_SESSION['user_id'])) {
            header('Location: ' . BASE_URL . '/login');
            exit;
        }
        
        $pageTitle = "Control de Egresos";
        require_once __DIR__ . '/../views/egresos/index.php';
    }
}
