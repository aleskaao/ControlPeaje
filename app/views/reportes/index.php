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
                <h1>Reportes Mensuales</h1>
                <p>Visualiza reportes detallados por trabajador y resumen general.</p>
            </div>
        </header>
        
        <div class="content-section content-section-body mb-3">
            <div class="filter-bar">
                <label>Filtro:</label>
                <input type="text" class="form-control" placeholder="Buscar...">
                <label>Mes:</label>
                <select class="form-control select-control">
                    <option>Enero</option>
                    <option>Febrero</option>
                    <option>Marzo</option>
                </select>
            </div>
        </div>

        <div class="stats-grid stats-grid-report-cards mb-3">
            <!-- Domi -->
            <div class="stat-card stat-card-full">
                <div class="stat-info stat-card-full">
                    <h3 class="stat-title-normal">Domi</h3>
                    <div class="worker-card-content">
                        <div class="worker-card-row">
                            <span>11 Enero</span>
                            <span class="stat-value stat-value-sm">590</span>
                        </div>
                        <div class="worker-card-row">
                            <span>13 Enero</span>
                            <span class="stat-value stat-value-sm">800</span>
                        </div>
                        <div class="worker-card-total">
                            <span class="user-name-bold">Total:</span>
                            <span class="stat-value stat-value-md">1,390</span>
                        </div>
                        <div class="worker-card-payment">
                            <span class="user-name-bold">Pago 30%:</span>
                            <span class="user-name-bold text-success">417</span>
                        </div>
                        <div class="worker-card-actions">
                            <button class="btn-primary btn-sm">Ingresos</button>
                            <button class="btn-primary btn-sm btn-danger">Egresos</button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Adriel -->
            <div class="stat-card stat-card-full">
                <div class="stat-info stat-card-full">
                    <h3 class="stat-title-normal">Adriel</h3>
                    <div class="worker-card-content">
                        <div class="worker-card-row">
                            <span>12 Enero</span>
                            <span class="stat-value stat-value-sm">850</span>
                        </div>
                        <div class="worker-card-row">
                            <span>14 Enero</span>
                            <span class="stat-value stat-value-sm">590</span>
                        </div>
                        <div class="worker-card-total">
                            <span class="user-name-bold">Total:</span>
                            <span class="stat-value stat-value-md">1,440</span>
                        </div>
                        <div class="worker-card-payment">
                            <span class="user-name-bold">Pago 30%:</span>
                            <span class="user-name-bold text-success">432</span>
                        </div>
                        <div class="worker-card-actions">
                            <button class="btn-primary btn-sm">Ingresos</button>
                            <button class="btn-primary btn-sm btn-danger">Egresos</button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Johann -->
            <div class="stat-card stat-card-full">
                <div class="stat-info stat-card-full">
                    <h3 class="stat-title-normal">Johann</h3>
                    <div class="worker-card-content">
                        <div class="worker-card-row">
                            <span>-</span>
                            <span class="stat-value stat-value-sm">-</span>
                        </div>
                        <div class="worker-card-total">
                            <span class="user-name-bold">Total:</span>
                            <span class="stat-value stat-value-md">0</span>
                        </div>
                        <div class="worker-card-payment">
                            <span class="user-name-bold">Pago 30%:</span>
                            <span class="user-name-bold text-success">0</span>
                        </div>
                        <div class="worker-card-actions">
                            <button class="btn-primary btn-sm">Ingresos</button>
                            <button class="btn-primary btn-sm btn-danger">Egresos</button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Edwin -->
            <div class="stat-card stat-card-full">
                <div class="stat-info stat-card-full">
                    <h3 class="stat-title-normal">Edwin</h3>
                    <div class="worker-card-content">
                        <div class="worker-card-row">
                            <span>-</span>
                            <span class="stat-value stat-value-sm">-</span>
                        </div>
                        <div class="worker-card-total">
                            <span class="user-name-bold">Total:</span>
                            <span class="stat-value stat-value-md">0</span>
                        </div>
                        <div class="worker-card-payment">
                            <span class="user-name-bold">Pago 30%:</span>
                            <span class="user-name-bold text-success">0</span>
                        </div>
                        <div class="worker-card-actions">
                            <button class="btn-primary btn-sm">Ingresos</button>
                            <button class="btn-primary btn-sm btn-danger">Egresos</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="summary-buttons mb-3">
            <button class="btn-primary btn-lg">
                <i class='bx bx-trending-up'></i> Ingresos
            </button>
            <button class="btn-primary btn-lg btn-danger">
                <i class='bx bx-trending-down'></i> Egresos
            </button>
        </div>

        <div class="content-section mb-3">
            <div class="content-section-header">
                <h2>Otros Egresos</h2>
            </div>
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Fecha</th>
                            <th>Descripción</th>
                            <th># Recibo</th>
                            <th>Monto</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td colspan="4" class="empty-state-table">
                                <i class='bx bx-receipt'></i>
                                No hay otros egresos registrados.
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Ingresos Totales</h3>
                    <div class="stat-value">$0.00</div>
                </div>
                <div class="stat-icon success">
                    <i class='bx bx-trending-up'></i>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Egresos Totales</h3>
                    <div class="stat-value">$0.00</div>
                </div>
                <div class="stat-icon danger">
                    <i class='bx bx-trending-down'></i>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-info">
                    <h3>Caja</h3>
                    <div class="stat-value">$0.00</div>
                </div>
                <div class="stat-icon">
                    <i class='bx bx-wallet'></i>
                </div>
            </div>
        </div>
    </main>
</div>

<?php require_once __DIR__ . '/../partials/footer.php'; ?>
