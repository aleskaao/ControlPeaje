<?php
namespace App\Controllers;

use App\Dao\UserDAO;

class UsersController {
    public function index() {
        session_start();
        if (!isset($_SESSION['user_id'])) {
            header('Location: ' . BASE_URL . '/login');
            exit;
        }

        $userDAO = new UserDAO();
        $users = $userDAO->getAll();
        
        $pageTitle = "Gestión de Usuarios";
        require_once __DIR__ . '/../views/usuarios/index.php'; 
    }
}
