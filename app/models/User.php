<?php
namespace App\Models;

class User {
    private $id;
    private $username;
    private $password;
    private $name;
    private $role;

    public function __construct($id = null, $username = null, $password = null, $name = null, $role = 'worker') {
        $this->id = $id;
        $this->username = $username;
        $this->password = $password;
        $this->name = $name;
        $this->role = $role;
    }

    // Getters
    public function getId() { return $this->id; }
    public function getUsername() { return $this->username; }
    public function getPassword() { return $this->password; }
    public function getName() { return $this->name; }
    public function getRole() { return $this->role; }

    // Setters
    public function setId($id) { $this->id = $id; }
    public function setUsername($username) { $this->username = $username; }
    public function setPassword($password) { $this->password = $password; }
    public function setName($name) { $this->name = $name; }
    public function setRole($role) { $this->role = $role; }
}
