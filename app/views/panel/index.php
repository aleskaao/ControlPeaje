<?php require_once __DIR__ . '/../partials/head.php'; ?>

<div class="dashboard-container">
    <div class="sidebar-overlay"></div>
    <?php 
    $uri = str_replace(BASE_URL, '', parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));
    require_once __DIR__ . '/../partials/sidebar.php'; 
    ?>
    
    <main class="main-content">
        

        <header class="top-header">
            <div class="welcome-text">
                <h1>Hola, <?= htmlspecialchars($_SESSION['user_name'] ?? 'Usuario') ?></h1>
                <p>Aquí tienes un resumen de la actividad de hoy</p>
            </div>
            <div class="action-buttons">
                <button class="btn-primary">
                    <i class='bx bx-plus'></i> Nuevo Registro
                </button>
            </div>
        </header>
        
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Vehículos Hoy</h3>
                    <div class="stat-value">1,204</div>
                </div>
                <div class="stat-icon">
                    <i class='bx bxs-car'></i>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Recaudación</h3>
                    <div class="stat-value">$45,200</div>
                </div>
                <div class="stat-icon success">
                    <i class='bx bx-dollar'></i>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Incidencias</h3>
                    <div class="stat-value">3</div>
                </div>
                <div class="stat-icon danger">
                    <i class='bx bx-bell'></i>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Operadores</h3>
                    <div class="stat-value">8</div>
                </div>
                <div class="stat-icon info">
                    <i class='bx bxs-group'></i>
                </div>
            </div>
        </div>

        <div class="content-section content-section-body">
            <h2 class="mb-2">Actividad Reciente</h2>
            <div class="empty-state">
                <i class='bx bx-data'></i>
                <p>No hay datos recientes para mostrar.</p>
            </div>
        </div>
    </main>
</div>

<?php require_once __DIR__ . '/../partials/footer.php'; ?>
