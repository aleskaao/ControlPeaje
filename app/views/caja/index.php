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
                <h1>Caja</h1>
                <p>Control de movimientos de caja.</p>
            </div>
        </header>
        
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Caja</h3>
                    <div class="stat-value">$0.00</div>
                </div>
                <div class="stat-icon">
                    <i class='bx bx-wallet'></i>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Ingreso total</h3>
                    <div class="stat-value">$0.00</div>
                </div>
                <div class="stat-icon success">
                    <i class='bx bx-trending-up'></i>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Egreso total</h3>
                    <div class="stat-value">$0.00</div>
                </div>
                <div class="stat-icon danger">
                    <i class='bx bx-trending-down'></i>
                </div>
            </div>
        </div>

        <div class="content-section content-section-body mb-3">
            <div class="filter-bar">
                <label>Filtrado:</label>
                <select class="form-control select-control">
                    <option>Mes</option>
                    <option>Enero</option>
                    <option>Febrero</option>
                    <option>Marzo</option>
                </select>
                <select class="form-control select-control">
                    <option>Todos</option>
                    <option>Ingreso</option>
                    <option>Egreso</option>
                </select>
            </div>
        </div>

        <div class="content-section">
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>N°</th>
                            <th>Movimiento</th>
                            <th>Fecha</th>
                            <th>Descripción</th>
                            <th>Monto</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td colspan="5" class="empty-state-table">
                                <i class='bx bx-wallet-alt'></i>
                                No hay movimientos registrados.
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<?php require_once __DIR__ . '/../partials/footer.php'; ?>
