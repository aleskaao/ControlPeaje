<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Control Peaje</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <!-- Boxicons -->
    <link href='https://unpkg.com/boxicons@2.1.4/css/boxicons.min.css' rel='stylesheet'>
    <!-- Login CSS -->
    <link rel="stylesheet" href="<?= BASE_URL ?>/assets/css/login.css">
</head>
<body class="login-body">
    <!-- Decorative Ambient Blobs -->
    <div class="blob blob-1"></div>
    <div class="blob blob-2"></div>

    <div class="login-card">
        <div class="login-header">
            <h1>Bienvenido</h1>
            <p>Sistema de Control de Peaje</p>
        </div>
        
        <?php if(isset($error)): ?>
            <div class="alert-error">
                <i class='bx bx-error-circle'></i>
                <span><?= $error ?></span>
            </div>
        <?php endif; ?>

        <form action="<?= BASE_URL ?>/login" method="POST">
            <div class="input-group">
                <div class="input-wrapper">
                    <input type="text" id="username" name="username" class="form-control" placeholder="Ingrese su usuario" required>
                    <i class='bx bx-user'></i>
                </div>
            </div>
            
            <div class="input-group">
                <div class="input-wrapper">
                    <input type="password" id="password" name="password" class="form-control" placeholder="••••••••" required>
                    <i class='bx bx-lock-alt'></i>
                    <button type="button" class="password-toggle" id="togglePassword">
                        <i class='bx bx-hide'></i>
                    </button>
                </div>
            </div>
            
            <button type="submit" class="btn-primary w-full">
                <span>Iniciar Sesión</span>
                <i class='bx bx-right-arrow-alt'></i>
            </button>
        </form>
    </div>
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        // Toggle password visibility
        const togglePassword = document.getElementById('togglePassword');
        const passwordInput = document.getElementById('password');
        
        if (togglePassword && passwordInput) {
            togglePassword.addEventListener('click', function(e) {
                e.preventDefault();
                
                const type = passwordInput.getAttribute('type') === 'password' ? 'text' : 'password';
                passwordInput.setAttribute('type', type);
                
                // Change icon
                const icon = this.querySelector('i');
                if (type === 'password') {
                    icon.classList.remove('bx-show');
                    icon.classList.add('bx-hide');
                } else {
                    icon.classList.remove('bx-hide');
                    icon.classList.add('bx-show');
                }
            });
        }
    </script>
