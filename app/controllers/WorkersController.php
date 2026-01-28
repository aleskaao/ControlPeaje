<?php
namespace App\Controllers;

class WorkersController {
    public function index() {
        session_start();
        if (!isset($_SESSION['user_id'])) {
            header('Location: ' . BASE_URL . '/login');
            exit;
        }
        
        $pageTitle = "Administración de Trabajadores";
        require_once __DIR__ . '/../views/trabajadores/index.php';
    }
}
