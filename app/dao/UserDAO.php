<?php
namespace App\Dao;

use App\Config\Database;
use App\Models\User;
use PDO;

class UserDAO {
    private $conn;
    private $table_name = "Usuario";

    public function __construct() {
        $database = new Database();
        $this->conn = $database->getConnection();
    }

    public function login($username, $password) {
        $query = "SELECT idUsuario, username, password, nombre, id_rol FROM " . $this->table_name . " WHERE username = :username AND estado = 1 LIMIT 0,1";
        
        try {
            $stmt = $this->conn->prepare($query);
            $username = htmlspecialchars(strip_tags($username));
            $stmt->bindParam(':username', $username);
            $stmt->execute();

            if ($stmt->rowCount() > 0) {
                $row = $stmt->fetch(PDO::FETCH_ASSOC);
                $db_password = $row['password'];

                // Verify password (SHA-256)
                if (hash('sha256', $password) === $db_password) {
                    return new User($row['idUsuario'], $row['username'], $row['password'], $row['nombre'], $row['id_rol']);
                }
                // Fallback: Plain text
                elseif ($password === $db_password) {
                    return new User($row['idUsuario'], $row['username'], $row['password'], $row['nombre'], $row['id_rol']);
                }
            }
        } catch (\PDOException $e) {
            return null;
        }
        
        return null;
    }

    public function getAll() {
        $query = "SELECT idUsuario, username, nombre, id_rol FROM " . $this->table_name . " WHERE estado = 1 ORDER BY nombre ASC";
        
        try {
            $stmt = $this->conn->prepare($query);
            $stmt->execute();

            $users = [];
            while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
                $users[] = new User($row['idUsuario'], $row['username'], null, $row['nombre'], $row['id_rol']);
            }
            return $users;
        } catch (\PDOException $e) {
            return [];
        }
    }
}
