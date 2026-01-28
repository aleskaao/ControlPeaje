<aside class="sidebar">
    <div class="sidebar-logo">
        <i class='bx bxs-car-garage'></i>
        <span>ControlPeaje</span>
    </div>
    
    <nav class="nav-links">
        <li class="nav-item">
            <a href="<?= BASE_URL ?>/dashboard" class="<?= $uri === '/dashboard' ? 'active' : '' ?>">
                <i class='bx bxs-dashboard'></i>
                <span>Panel</span>
            </a>
        </li>
        <li class="nav-item">
            <a href="<?= BASE_URL ?>/workers" class="<?= $uri === '/workers' ? 'active' : '' ?>">
                <i class='bx bx-group'></i>
                <span>Trabajadores</span>
            </a>
        </li>
        <li class="nav-item">
            <a href="<?= BASE_URL ?>/income" class="<?= $uri === '/income' ? 'active' : '' ?>">
                <i class='bx bx-trending-up'></i>
                <span>Ingresos</span>
            </a>
        </li>
        <li class="nav-item">
            <a href="<?= BASE_URL ?>/expenses" class="<?= $uri === '/expenses' ? 'active' : '' ?>">
                <i class='bx bx-trending-down'></i>
                <span>Egresos</span>
            </a>
        </li>
        <li class="nav-item">
            <a href="<?= BASE_URL ?>/cash" class="<?= $uri === '/cash' ? 'active' : '' ?>">
                <i class='bx bx-wallet'></i>
                <span>Caja</span>
            </a>
        </li>
        <li class="nav-item">
            <a href="<?= BASE_URL ?>/reports" class="<?= $uri === '/reports' ? 'active' : '' ?>">
                <i class='bx bxs-report'></i>
                <span>Reportes</span>
            </a>
        </li>
        <li class="nav-item">
            <a href="<?= BASE_URL ?>/users" class="<?= $uri === '/users' ? 'active' : '' ?>">
                <i class='bx bxs-user-detail'></i>
                <span>Usuarios</span>
            </a>
        </li>
    </nav>

    <div class="user-profile">
        <div class="avatar">
            <?= substr($_SESSION['user_name'] ?? 'U', 0, 1) ?>
        </div>
        <div class="user-info">
            <span class="user-name"><?= $_SESSION['user_name'] ?? 'Usuario' ?></span>
            <span class="user-role"><?= ucfirst($_SESSION['user_role'] ?? 'worker') ?></span>
        </div>
        <a href="<?= BASE_URL ?>/logout" class="logout-link">
            <i class='bx bx-log-out' title="Cerrar Sesión"></i>
        </a>
    </div>
</aside>
