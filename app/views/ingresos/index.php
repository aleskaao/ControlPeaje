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
                <h1>Control diario de Ingresos</h1>
                <p>Registra y gestiona los ingresos diarios por trabajador.</p>
            </div>
            <div class="action-buttons">
                <button class="btn-primary">
                    <i class='bx bx-plus'></i> Nuevo
                </button>
            </div>
        </header>
        
        <div class="stats-grid stats-grid-worker-cards">
            <div class="stat-card stat-card-full">
                <div class="stat-info stat-card-full">
                    <h3 class="stat-title-normal">Domi</h3>
                    <div class="worker-card-content">
                        <div class="worker-card-row">
                            <span>11 Enero</span>
                            <span class="stat-value stat-value-sm">590</span>
                        </div>
                        <div class="worker-card-row no-border">
                            <span>13 Enero</span>
                            <span class="stat-value stat-value-sm">800</span>
                        </div>
                    </div>
                </div>
            </div>
            <div class="stat-card stat-card-full">
                <div class="stat-info stat-card-full">
                    <h3 class="stat-title-normal">Adriel</h3>
                    <div class="worker-card-content">
                        <div class="worker-card-row">
                            <span>12 Enero</span>
                            <span class="stat-value stat-value-sm">850</span>
                        </div>
                        <div class="worker-card-row no-border">
                            <span>14 Enero</span>
                            <span class="stat-value stat-value-sm">590</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="content-section">
            <div class="content-section-header">
                <h2>Tabla Ingresos (mensual)</h2>
            </div>
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Monto</th>
                            <th>Descripción</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td colspan="3" class="empty-state-table">
                                <i class='bx bx-data'></i>
                                No hay ingresos registrados para este mes.
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<?php require_once __DIR__ . '/../partials/footer.php'; ?>
