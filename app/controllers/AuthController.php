<?php
namespace App\Controllers;

use App\Dao\UserDAO;

class AuthController {
    public function index() {
        if (session_status() === PHP_SESSION_NONE) session_start();
        
        // Redirect if already logged in
        if (isset($_SESSION['user_id'])) {
            header('Location: ' . BASE_URL . '/dashboard');
            exit;
        }
        
        require_once __DIR__ . '/../views/autenticacion/login.php';
    }

    public function login() {
        if (session_status() === PHP_SESSION_NONE) session_start();

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $username = $_POST['username'] ?? '';
            $password = $_POST['password'] ?? '';

            $userDAO = new UserDAO();
            $user = $userDAO->login($username, $password);

            if ($user) {
                $_SESSION['user_id'] = $user->getId();
                $_SESSION['user_name'] = $user->getName();
                $_SESSION['user_role'] = $user->getRole();
                
                // Dynamic redirection using BASE_URL constant defined in index.php
                header('Location: ' . BASE_URL . '/dashboard');
                exit;
            } else {
                $error = "Usuario o contraseña inválidos";
                require_once __DIR__ . '/../views/autenticacion/login.php';
            }
        }
    }

    public function logout() {
        if (session_status() === PHP_SESSION_NONE) session_start();
        session_destroy();
        header('Location: ' . BASE_URL . '/');
        exit;
    }
}
