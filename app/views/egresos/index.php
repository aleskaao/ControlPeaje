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
                <h1>Control de Egresos</h1>
                <p>Registra y gestiona los egresos del peaje.</p>
            </div>
            <div class="action-buttons">
                <button class="btn-primary">
                    <i class='bx bx-plus'></i> Nuevo
                </button>
            </div>
        </header>
        
        <div class="content-section">
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Descripción</th>
                            <th># Recibo</th>
                            <th>Monto</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td colspan="5" class="empty-state-table">
                                <i class='bx bx-receipt'></i>
                                No hay egresos registrados.
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<?php require_once __DIR__ . '/../partials/footer.php'; ?>
