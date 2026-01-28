<?php require_once __DIR__ . '/../partials/head.php'; ?>

<div class="dashboard-container">
    <div class="sidebar-overlay"></div>
    <?php 
    $uri = str_replace(BASE_URL, '', parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));
    require_once __DIR__ . '/../partials/sidebar.php'; 
    ?>
    
    <main class="main-content">
        <div class="mobile-header">
            <button class="mobile-menu-btn">
                <i class='bx bx-menu'></i>
            </button>
            <h3>Control Peaje</h3>
        </div>

        <header class="top-header">
            <div class="welcome-text">
                <h1>Gestión de Usuarios y Trabajadores</h1>
                <p>Administra el acceso y roles del personal.</p>
            </div>
            <div class="action-buttons">
                <button class="btn-primary">
                    <i class='bx bx-user-plus'></i> Nuevo Usuario
                </button>
            </div>
        </header>
        
        <div class="content-section">
            <?php if (empty($users)): ?>
                <div class="empty-state">
                    <i class='bx bx-user-x'></i>
                    <p>No se encontraron usuarios registrados.</p>
                </div>
            <?php else: ?>
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Nombre</th>
                                <th>Usuario</th>
                                <th>Rol</th>
                                <th>Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php foreach ($users as $user): ?>
                            <tr>
                                <td>#<?= htmlspecialchars($user->getId()) ?></td>
                                <td>
                                    <div class="flex-center-gap">
                                        <div class="avatar avatar-sm">
                                            <?= strtoupper(substr($user->getName(), 0, 1)) ?>
                                        </div>
                                        <span class="user-name-bold"><?= htmlspecialchars($user->getName()) ?></span>
                                    </div>
                                </td>
                                <td><?= htmlspecialchars($user->getUsername()) ?></td>
                                <td>
                                    <?php 
                                    $role = $user->getRole(); 
                                    $badgeClass = 'badge-user';
                                    if ($role === 'admin') $badgeClass = 'badge-admin';
                                    if ($role === 'worker') $badgeClass = 'badge-worker';
                                    ?>
                                    <span class="badge <?= $badgeClass ?>"><?= htmlspecialchars($role) ?></span>
                                </td>
                                <td>
                                    <button class="btn-icon" title="Editar">
                                        <i class='bx bx-edit-alt'></i>
                                    </button>
                                    <button class="btn-icon delete" title="Eliminar">
                                        <i class='bx bx-trash'></i>
                                    </button>
                                </td>
                            </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
            <?php endif; ?>
        </div>
    </main>
</div>

<?php require_once __DIR__ . '/../partials/footer.php'; ?>
