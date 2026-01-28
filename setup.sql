



-- =====================================================
-- SISTEMA DE GESTIÓN DE COBRANZA DE VOLQUETES
-- Base de Datos Completa - VERSIÓN FINAL
-- =====================================================

-- Crear base de datos
CREATE DATABASE IF NOT EXISTS control_peaje;
USE control_peaje;

-- =====================================================
-- TABLAS PRINCIPALES
-- =====================================================

-- Tabla de Roles
CREATE TABLE Rol (
    idRol INT PRIMARY KEY AUTO_INCREMENT,
    Nombre VARCHAR(50) NOT NULL,
    Estado TINYINT(1) DEFAULT 1
);

-- Tabla de Permisos
CREATE TABLE Permiso (
    idPermiso INT PRIMARY KEY AUTO_INCREMENT,
    Nombre VARCHAR(50) NOT NULL,
    Descripcion VARCHAR(255)
);

-- Tabla de relación Rol-Permiso
CREATE TABLE RolPermiso (
    id_rol INT,
    id_permiso INT,
    PRIMARY KEY (id_rol, id_permiso),
    FOREIGN KEY (id_rol) REFERENCES Rol(idRol) ON DELETE CASCADE,
    FOREIGN KEY (id_permiso) REFERENCES Permiso(idPermiso) ON DELETE CASCADE
);

-- Tabla de Usuarios del sistema
CREATE TABLE Usuario (
    idUsuario INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    DNI CHAR(8) NOT NULL UNIQUE,
    celular VARCHAR(15),
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    estado TINYINT(1) DEFAULT 1,
    id_rol INT,
    FOREIGN KEY (id_rol) REFERENCES Rol(idRol)
);

-- Tabla de Personas (trabajadores)
CREATE TABLE Persona (
    idPersona INT PRIMARY KEY AUTO_INCREMENT,
    Nombre VARCHAR(100) NOT NULL,
    DNI CHAR(8) NOT NULL UNIQUE,
    Celular VARCHAR(15),
    Estado TINYINT(1) DEFAULT 1
);

-- Tabla de Ingresos
CREATE TABLE Ingreso (
    idIngreso INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL,
    monto DECIMAL(10,2) NOT NULL,
    descripcion VARCHAR(255),
    INDEX idx_fecha (fecha)
);

-- Tabla de Egresos
CREATE TABLE Egreso (
    idEgreso INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL,
    monto DECIMAL(10,2) NOT NULL,
    descripcion VARCHAR(255),
    recibo VARCHAR(50),
    INDEX idx_fecha (fecha)
);

-- Tabla de Trabajos (asignación quincenal)
CREATE TABLE Trabajo (
    idTrabajo INT PRIMARY KEY AUTO_INCREMENT,
    idPersona INT NOT NULL,
    idIngreso INT, 
    idEgreso INT, 
    fecha_trabajo DATE NOT NULL COMMENT 'Fecha de inicio del trabajo',
    monto_total DECIMAL(10,2) DEFAULT 0 COMMENT 'Total acumulado del historial', 
    pago_persona DECIMAL(10,2) DEFAULT 0 COMMENT 'Comisión 30% para la persona',
    estado TINYINT(1) DEFAULT 1 COMMENT '1=Abierto, 0=Cerrado',
    FOREIGN KEY (idPersona) REFERENCES Persona(idPersona),
    FOREIGN KEY (idIngreso) REFERENCES Ingreso(idIngreso),
    FOREIGN KEY (idEgreso) REFERENCES Egreso(idEgreso),
    INDEX idx_fecha_trabajo (fecha_trabajo),
    INDEX idx_estado (estado)
);

-- Tabla de Historial de Trabajo Diario
CREATE TABLE HistorialTrabajo (
    idHistorial INT PRIMARY KEY AUTO_INCREMENT,
    idTrabajo INT NOT NULL,
    fecha_diaria DATE NOT NULL,
    monto_diario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (idTrabajo) REFERENCES Trabajo(idTrabajo) ON DELETE CASCADE,
    INDEX idx_fecha_diaria (fecha_diaria)
);

-- Tabla de Caja (Control mensual)
CREATE TABLE Caja (
    idCaja INT PRIMARY KEY AUTO_INCREMENT,
    fecha DATE NOT NULL COMMENT 'Primer día del mes que representa',
    saldo_inicial DECIMAL(10,2) NOT NULL DEFAULT 0,
    total_ingresos DECIMAL(10,2) NOT NULL DEFAULT 0,
    total_egresos DECIMAL(10,2) NOT NULL DEFAULT 0,
    saldo_final DECIMAL(10,2) NOT NULL DEFAULT 0,
    estado TINYINT(1) DEFAULT 1 COMMENT '1=Abierta, 0=Cerrada',
    fecha_cierre DATETIME,
    INDEX idx_fecha (fecha),
    INDEX idx_estado (estado)
);

-- Tabla de Movimientos de Caja
CREATE TABLE Movimiento_Caja (
    idMovimiento INT PRIMARY KEY AUTO_INCREMENT,
    idCaja INT NOT NULL,
    tipo ENUM('ingreso', 'egreso') NOT NULL,
    idIngreso INT,
    idEgreso INT,
    monto DECIMAL(10,2) NOT NULL,
    descripcion VARCHAR(255),
    fecha_movimiento DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (idCaja) REFERENCES Caja(idCaja) ON DELETE CASCADE,
    FOREIGN KEY (idIngreso) REFERENCES Ingreso(idIngreso),
    FOREIGN KEY (idEgreso) REFERENCES Egreso(idEgreso),
    INDEX idx_tipo (tipo),
    INDEX idx_fecha (fecha_movimiento)
);

-- =====================================================
-- STORED PROCEDURES - GESTIÓN DE TRABAJOS
-- =====================================================

-- 1. CALCULAR TOTALES DEL TRABAJO
DELIMITER //
DROP PROCEDURE IF EXISTS sp_calcular_totales_trabajo//
CREATE PROCEDURE sp_calcular_totales_trabajo(IN p_idTrabajo INT)
BEGIN
    DECLARE v_total DECIMAL(10,2);
    
    -- Calcular suma del historial
    SELECT IFNULL(SUM(monto_diario), 0) INTO v_total
    FROM HistorialTrabajo
    WHERE idTrabajo = p_idTrabajo;
    
    -- Actualizar trabajo con total y comisión 30%
    UPDATE Trabajo
    SET monto_total = v_total,
        pago_persona = v_total * 0.30
    WHERE idTrabajo = p_idTrabajo;
END//
DELIMITER ;

-- 2. CERRAR UN TRABAJO
DELIMITER //
DROP PROCEDURE IF EXISTS sp_cerrar_trabajo//
CREATE PROCEDURE sp_cerrar_trabajo(
    IN p_idTrabajo INT,
    IN p_descripcion_ingreso VARCHAR(255),
    IN p_descripcion_egreso VARCHAR(255),
    IN p_recibo_egreso VARCHAR(50)
)
BEGIN
    DECLARE v_monto_total DECIMAL(10,2);
    DECLARE v_pago_persona DECIMAL(10,2);
    DECLARE v_fecha_trabajo DATE;
    DECLARE v_idPersona INT;
    DECLARE v_nombre_persona VARCHAR(100);
    DECLARE v_idIngreso INT;
    DECLARE v_idEgreso INT;
    DECLARE v_estado INT;
    
    -- Verificar si el trabajo existe y está abierto
    SELECT estado INTO v_estado
    FROM Trabajo
    WHERE idTrabajo = p_idTrabajo;
    
    IF v_estado IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El trabajo no existe';
    END IF;
    
    IF v_estado = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Este trabajo ya está cerrado';
    END IF;
    
    -- Obtener datos del trabajo
    SELECT monto_total, pago_persona, fecha_trabajo, idPersona
    INTO v_monto_total, v_pago_persona, v_fecha_trabajo, v_idPersona
    FROM Trabajo
    WHERE idTrabajo = p_idTrabajo;
    
    -- Obtener nombre de la persona
    SELECT Nombre INTO v_nombre_persona
    FROM Persona
    WHERE idPersona = v_idPersona;
    
    -- Registrar INGRESO (cobranza total)
    INSERT INTO Ingreso (fecha, monto, descripcion)
    VALUES (
        v_fecha_trabajo,
        v_monto_total,
        CONCAT(p_descripcion_ingreso, ' - ', v_nombre_persona)
    );
    SET v_idIngreso = LAST_INSERT_ID();
    
    -- Registrar EGRESO (30% comisión)
    INSERT INTO Egreso (fecha, monto, descripcion, recibo)
    VALUES (
        v_fecha_trabajo,
        v_pago_persona,
        CONCAT(p_descripcion_egreso, ' - ', v_nombre_persona, ' (30%)'),
        p_recibo_egreso
    );
    SET v_idEgreso = LAST_INSERT_ID();
    
    -- Actualizar trabajo con las referencias
    UPDATE Trabajo
    SET idIngreso = v_idIngreso,
        idEgreso = v_idEgreso,
        estado = 0
    WHERE idTrabajo = p_idTrabajo;
    
    -- Retornar confirmación
    SELECT 
        'Trabajo cerrado exitosamente' AS Mensaje,
        v_idIngreso AS ID_Ingreso,
        v_idEgreso AS ID_Egreso,
        CONCAT('S/ ', FORMAT(v_monto_total, 2)) AS Total_Ingreso,
        CONCAT('S/ ', FORMAT(v_pago_persona, 2)) AS Total_Egreso_Comision;
END//
DELIMITER ;

-- 3. REGISTRAR EGRESO OPERATIVO
DELIMITER //
DROP PROCEDURE IF EXISTS sp_registrar_egreso_operativo//
CREATE PROCEDURE sp_registrar_egreso_operativo(
    IN p_fecha DATE,
    IN p_monto DECIMAL(10,2),
    IN p_descripcion VARCHAR(255),
    IN p_recibo VARCHAR(50)
)
BEGIN
    INSERT INTO Egreso (fecha, monto, descripcion, recibo)
    VALUES (p_fecha, p_monto, p_descripcion, p_recibo);
    
    SELECT 
        'Egreso registrado exitosamente' AS Mensaje,
        LAST_INSERT_ID() AS ID_Egreso,
        CONCAT('S/ ', FORMAT(p_monto, 2)) AS Monto;
END//
DELIMITER ;

-- =====================================================
-- STORED PROCEDURES - GESTIÓN DE CAJA
-- =====================================================

-- 4. GESTIÓN AUTOMÁTICA DE CAJAS
DELIMITER //
DROP PROCEDURE IF EXISTS sp_gestionar_caja_automatica//
CREATE PROCEDURE sp_gestionar_caja_automatica(IN p_fecha DATE)
BEGIN
    DECLARE v_mes_actual INT;
    DECLARE v_anio_actual INT;
    DECLARE v_mes_anterior INT;
    DECLARE v_anio_anterior INT;
    DECLARE v_idCaja_actual INT;
    DECLARE v_idCaja_anterior INT;
    DECLARE v_fecha_caja DATE;
    DECLARE v_saldo_inicial DECIMAL(10,2);
    
    -- Extraer mes y año de la fecha
    SET v_mes_actual = MONTH(p_fecha);
    SET v_anio_actual = YEAR(p_fecha);
    
    -- Calcular mes y año anterior
    IF v_mes_actual = 1 THEN
        SET v_mes_anterior = 12;
        SET v_anio_anterior = v_anio_actual - 1;
    ELSE
        SET v_mes_anterior = v_mes_actual - 1;
        SET v_anio_anterior = v_anio_actual;
    END IF;
    
    -- Fecha de la caja (primer día del mes)
    SET v_fecha_caja = DATE(CONCAT(v_anio_actual, '-', LPAD(v_mes_actual, 2, '0'), '-01'));
    
    -- ========================================
    -- 1. CERRAR CAJA DEL MES ANTERIOR (si existe y está abierta)
    -- ========================================
    SELECT idCaja INTO v_idCaja_anterior
    FROM Caja
    WHERE MONTH(fecha) = v_mes_anterior 
        AND YEAR(fecha) = v_anio_anterior
        AND estado = 1
    LIMIT 1;
    
    IF v_idCaja_anterior IS NOT NULL THEN
        UPDATE Caja
        SET estado = 0,
            fecha_cierre = NOW()
        WHERE idCaja = v_idCaja_anterior;
    END IF;
    
    -- ========================================
    -- 2. VERIFICAR SI EXISTE CAJA DEL MES ACTUAL
    -- ========================================
    SELECT idCaja INTO v_idCaja_actual
    FROM Caja
    WHERE MONTH(fecha) = v_mes_actual 
        AND YEAR(fecha) = v_anio_actual
    LIMIT 1;
    
    -- ========================================
    -- 3. SI NO EXISTE, CREAR CAJA DEL MES ACTUAL
    -- ========================================
    IF v_idCaja_actual IS NULL THEN
        -- Obtener saldo final del mes anterior como saldo inicial
        SELECT IFNULL(saldo_final, 0) INTO v_saldo_inicial
        FROM Caja
        WHERE fecha < v_fecha_caja
        ORDER BY fecha DESC
        LIMIT 1;
        
        -- Crear nueva caja
        INSERT INTO Caja (
            fecha,
            saldo_inicial,
            saldo_final,
            estado
        ) VALUES (
            v_fecha_caja,
            v_saldo_inicial,
            v_saldo_inicial,
            1
        );
    END IF;
END//
DELIMITER ;

-- 5. RECALCULAR SALDOS DE CAJAS POSTERIORES
DELIMITER //
DROP PROCEDURE IF EXISTS sp_recalcular_saldos_posteriores//
CREATE PROCEDURE sp_recalcular_saldos_posteriores(IN p_idCaja INT)
BEGIN
    DECLARE v_fecha_modificada DATE;
    DECLARE v_saldo_final DECIMAL(10,2);
    DECLARE done INT DEFAULT 0;
    DECLARE v_idCaja_posterior INT;
    
    -- Obtener fecha y saldo de la caja modificada
    SELECT fecha, saldo_final INTO v_fecha_modificada, v_saldo_final
    FROM Caja
    WHERE idCaja = p_idCaja;
    
    -- Cursor para cajas posteriores
    BEGIN
        DECLARE cur_cajas_posteriores CURSOR FOR
            SELECT idCaja
            FROM Caja
            WHERE fecha > v_fecha_modificada
            ORDER BY fecha ASC;
        
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
        
        OPEN cur_cajas_posteriores;
        
        read_loop: LOOP
            FETCH cur_cajas_posteriores INTO v_idCaja_posterior;
            IF done THEN
                LEAVE read_loop;
            END IF;
            
            -- Actualizar saldo inicial y final
            UPDATE Caja
            SET saldo_inicial = v_saldo_final,
                saldo_final = v_saldo_final + total_ingresos - total_egresos
            WHERE idCaja = v_idCaja_posterior;
            
            -- Actualizar para la siguiente iteración
            SELECT saldo_final INTO v_saldo_final
            FROM Caja
            WHERE idCaja = v_idCaja_posterior;
        END LOOP;
        
        CLOSE cur_cajas_posteriores;
    END;
END//
DELIMITER ;

-- 6. FORZAR APERTURA DE CAJA MENSUAL
DELIMITER //
DROP PROCEDURE IF EXISTS sp_forzar_apertura_mes//
CREATE PROCEDURE sp_forzar_apertura_mes(IN p_mes INT, IN p_anio INT)
BEGIN
    DECLARE v_fecha_caja DATE;
    
    SET v_fecha_caja = DATE(CONCAT(p_anio, '-', LPAD(p_mes, 2, '0'), '-01'));
    
    CALL sp_gestionar_caja_automatica(v_fecha_caja);
    
    SELECT 
        'Caja gestionada' AS Mensaje,
        CONCAT(
            CASE p_mes
                WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
                WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
                WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setiembre'
                WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
            END, ' ', p_anio
        ) AS Periodo;
END//
DELIMITER ;

-- 7. REGISTRAR INGRESO RETROACTIVO
DELIMITER //
DROP PROCEDURE IF EXISTS sp_registrar_ingreso_retroactivo//
CREATE PROCEDURE sp_registrar_ingreso_retroactivo(
    IN p_fecha DATE,
    IN p_monto DECIMAL(10,2),
    IN p_descripcion VARCHAR(255)
)
BEGIN
    DECLARE v_mes INT;
    DECLARE v_anio INT;
    
    SET v_mes = MONTH(p_fecha);
    SET v_anio = YEAR(p_fecha);
    
    -- Insertar el ingreso (el trigger se encargará del resto)
    INSERT INTO Ingreso (fecha, monto, descripcion)
    VALUES (p_fecha, p_monto, CONCAT('[RETROACTIVO] ', p_descripcion));
    
    SELECT 
        'Ingreso retroactivo registrado' AS Mensaje,
        LAST_INSERT_ID() AS ID_Ingreso,
        CONCAT(CASE v_mes
            WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
            WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
            WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setiembre'
            WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
        END, ' ', v_anio) AS Periodo_Afectado,
        CONCAT('S/ ', FORMAT(p_monto, 2)) AS Monto,
        'Los saldos de meses posteriores se recalcularon automáticamente' AS Nota;
END//
DELIMITER ;

-- 8. REGISTRAR EGRESO RETROACTIVO
DELIMITER //
DROP PROCEDURE IF EXISTS sp_registrar_egreso_retroactivo//
CREATE PROCEDURE sp_registrar_egreso_retroactivo(
    IN p_fecha DATE,
    IN p_monto DECIMAL(10,2),
    IN p_descripcion VARCHAR(255),
    IN p_recibo VARCHAR(50)
)
BEGIN
    DECLARE v_mes INT;
    DECLARE v_anio INT;
    
    SET v_mes = MONTH(p_fecha);
    SET v_anio = YEAR(p_fecha);
    
    -- Insertar el egreso (el trigger se encargará del resto)
    INSERT INTO Egreso (fecha, monto, descripcion, recibo)
    VALUES (p_fecha, p_monto, CONCAT('[RETROACTIVO] ', p_descripcion), p_recibo);
    
    SELECT 
        'Egreso retroactivo registrado' AS Mensaje,
        LAST_INSERT_ID() AS ID_Egreso,
        CONCAT(CASE v_mes
            WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
            WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
            WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setiembre'
            WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
        END, ' ', v_anio) AS Periodo_Afectado,
        CONCAT('S/ ', FORMAT(p_monto, 2)) AS Monto,
        'Los saldos de meses posteriores se recalcularon automáticamente' AS Nota;
END//
DELIMITER ;

-- 9. VER ESTADO DE TODAS LAS CAJAS
DELIMITER //
DROP PROCEDURE IF EXISTS sp_ver_todas_las_cajas//
CREATE PROCEDURE sp_ver_todas_las_cajas()
BEGIN
    SELECT 
        idCaja AS ID,
        CONCAT(
            CASE MONTH(fecha)
                WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
                WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
                WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setiembre'
                WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
            END, ' ', YEAR(fecha)
        ) AS Periodo,
        CONCAT('S/ ', FORMAT(saldo_inicial, 2)) AS Saldo_Inicial,
        CONCAT('S/ ', FORMAT(total_ingresos, 2)) AS Ingresos,
        CONCAT('S/ ', FORMAT(total_egresos, 2)) AS Egresos,
        CONCAT('S/ ', FORMAT(saldo_final, 2)) AS Saldo_Final,
        CASE WHEN estado = 1 THEN 'ABIERTA' ELSE 'CERRADA' END AS Estado,
        (SELECT COUNT(*) FROM Movimiento_Caja WHERE idCaja = Caja.idCaja) AS Movimientos,
        DATE_FORMAT(fecha_cierre, '%d/%m/%Y %H:%i') AS Fecha_Cierre
    FROM Caja
    ORDER BY fecha;
END//
DELIMITER ;

-- =====================================================
-- STORED PROCEDURES - REPORTES
-- =====================================================

-- 10. REPORTE QUINCENAL
DELIMITER //
DROP PROCEDURE IF EXISTS sp_reporte_quincenal//
CREATE PROCEDURE sp_reporte_quincenal(
    IN p_mes INT,
    IN p_anio INT,
    IN p_quincena ENUM('primera', 'segunda')
)
BEGIN
    DECLARE v_fecha_inicio DATE;
    DECLARE v_fecha_fin DATE;
    
    -- Determinar rango de fechas según quincena
    IF p_quincena = 'primera' THEN
        SET v_fecha_inicio = DATE(CONCAT(p_anio, '-', LPAD(p_mes, 2, '0'), '-01'));
        SET v_fecha_fin = DATE(CONCAT(p_anio, '-', LPAD(p_mes, 2, '0'), '-15'));
    ELSE
        SET v_fecha_inicio = DATE(CONCAT(p_anio, '-', LPAD(p_mes, 2, '0'), '-16'));
        SET v_fecha_fin = LAST_DAY(DATE(CONCAT(p_anio, '-', LPAD(p_mes, 2, '0'), '-01')));
    END IF;
    
    -- TÍTULO DEL REPORTE
    SELECT CONCAT(
        CASE p_quincena
            WHEN 'primera' THEN 'Primera Quincena (01-15)'
            ELSE CONCAT('Segunda Quincena (16-', DAY(v_fecha_fin), ')')
        END,
        ' - ',
        CASE p_mes
            WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
            WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
            WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setiembre'
            WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
        END,
        ' ', p_anio
    ) AS '========== PERÍODO ==========';
    
    -- REPORTE DE TRABAJOS
    SELECT 
        p.Nombre AS Persona,
        DATE_FORMAT(t.fecha_trabajo, '%d/%m/%Y') AS Fecha_Inicio,
        COUNT(h.idHistorial) AS Dias_Trabajados,
        CONCAT('S/ ', FORMAT(t.monto_total, 2)) AS Total_Ingreso,
        CONCAT('S/ ', FORMAT(t.pago_persona, 2)) AS 'Comisión_30%',
        CASE WHEN t.estado = 0 THEN 'Cerrado' ELSE 'Abierto' END AS Estado
    FROM Trabajo t
    INNER JOIN Persona p ON t.idPersona = p.idPersona
    LEFT JOIN HistorialTrabajo h ON t.idTrabajo = h.idTrabajo
    WHERE t.fecha_trabajo BETWEEN v_fecha_inicio AND v_fecha_fin
    GROUP BY t.idTrabajo, p.Nombre, t.fecha_trabajo, t.monto_total, t.pago_persona, t.estado
    ORDER BY t.fecha_trabajo, p.Nombre;
    
    -- RESUMEN DE INGRESOS Y EGRESOS
    SELECT 
        CONCAT('S/ ', FORMAT(IFNULL(SUM(i.monto), 0), 2)) AS Total_Ingresos,
        CONCAT('S/ ', FORMAT(IFNULL(SUM(e.monto), 0), 2)) AS Total_Egresos_Comisiones
    FROM Trabajo t
    LEFT JOIN Ingreso i ON t.idIngreso = i.idIngreso
    LEFT JOIN Egreso e ON t.idEgreso = e.idEgreso
    WHERE t.fecha_trabajo BETWEEN v_fecha_inicio AND v_fecha_fin
        AND t.estado = 0;
END//
DELIMITER ;

-- 11. REPORTE MENSUAL COMPLETO
DELIMITER //
DROP PROCEDURE IF EXISTS sp_reporte_mensual//
CREATE PROCEDURE sp_reporte_mensual(IN p_mes INT, IN p_anio INT)
BEGIN
    DECLARE v_total_ingresos DECIMAL(10,2);
    DECLARE v_total_egresos_comisiones DECIMAL(10,2);
    DECLARE v_otros_egresos DECIMAL(10,2);
    DECLARE v_total_egresos DECIMAL(10,2);
    DECLARE v_caja_mes DECIMAL(10,2);
    
    -- ============ PRIMERA QUINCENA ============
    SELECT CONCAT('==================== PRIMERA QUINCENA - ',
                  CASE p_mes
                      WHEN 1 THEN 'ENERO' WHEN 2 THEN 'FEBRERO' WHEN 3 THEN 'MARZO'
                      WHEN 4 THEN 'ABRIL' WHEN 5 THEN 'MAYO' WHEN 6 THEN 'JUNIO'
                      WHEN 7 THEN 'JULIO' WHEN 8 THEN 'AGOSTO' WHEN 9 THEN 'SETIEMBRE'
                      WHEN 10 THEN 'OCTUBRE' WHEN 11 THEN 'NOVIEMBRE' WHEN 12 THEN 'DICIEMBRE'
                  END, ' ', p_anio, ' ====================') AS '';
    CALL sp_reporte_quincenal(p_mes, p_anio, 'primera');
    
    -- ============ SEGUNDA QUINCENA ============
    SELECT CONCAT('==================== SEGUNDA QUINCENA - ',
                  CASE p_mes
                      WHEN 1 THEN 'ENERO' WHEN 2 THEN 'FEBRERO' WHEN 3 THEN 'MARZO'
                      WHEN 4 THEN 'ABRIL' WHEN 5 THEN 'MAYO' WHEN 6 THEN 'JUNIO'
                      WHEN 7 THEN 'JULIO' WHEN 8 THEN 'AGOSTO' WHEN 9 THEN 'SETIEMBRE'
                      WHEN 10 THEN 'OCTUBRE' WHEN 11 THEN 'NOVIEMBRE' WHEN 12 THEN 'DICIEMBRE'
                  END, ' ', p_anio, ' ====================') AS '';
    CALL sp_reporte_quincenal(p_mes, p_anio, 'segunda');
    
    -- ============ OTROS EGRESOS DEL MES ============
    SELECT CONCAT('========== OTROS EGRESOS - ', 
                  CASE p_mes
                      WHEN 1 THEN 'ENERO' WHEN 2 THEN 'FEBRERO' WHEN 3 THEN 'MARZO'
                      WHEN 4 THEN 'ABRIL' WHEN 5 THEN 'MAYO' WHEN 6 THEN 'JUNIO'
                      WHEN 7 THEN 'JULIO' WHEN 8 THEN 'AGOSTO' WHEN 9 THEN 'SETIEMBRE'
                      WHEN 10 THEN 'OCTUBRE' WHEN 11 THEN 'NOVIEMBRE' WHEN 12 THEN 'DICIEMBRE'
                  END, ' ', p_anio, ' ==========') AS '';
    
    SELECT 
        DATE_FORMAT(e.fecha, '%d/%m/%Y') AS Fecha,
        e.descripcion AS Descripción,
        IFNULL(e.recibo, '---') AS '# Recibo',
        CONCAT('S/ ', FORMAT(e.monto, 2)) AS Monto
    FROM Egreso e
    WHERE MONTH(e.fecha) = p_mes 
        AND YEAR(e.fecha) = p_anio
        AND e.idEgreso NOT IN (
            SELECT idEgreso FROM Trabajo WHERE idEgreso IS NOT NULL
        )
    ORDER BY e.fecha;
    
    -- Calcular totales
    SELECT IFNULL(SUM(monto), 0) INTO v_total_ingresos
    FROM Ingreso
    WHERE MONTH(fecha) = p_mes AND YEAR(fecha) = p_anio;
    
    SELECT IFNULL(SUM(e.monto), 0) INTO v_total_egresos_comisiones
    FROM Egreso e
    INNER JOIN Trabajo t ON e.idEgreso = t.idEgreso
    WHERE MONTH(e.fecha) = p_mes AND YEAR(e.fecha) = p_anio;
    
    SELECT IFNULL(SUM(monto), 0) INTO v_otros_egresos
    FROM Egreso
    WHERE MONTH(fecha) = p_mes 
        AND YEAR(fecha) = p_anio
        AND idEgreso NOT IN (
            SELECT idEgreso FROM Trabajo WHERE idEgreso IS NOT NULL
        );
    
    SET v_total_egresos = v_total_egresos_comisiones + v_otros_egresos;
    SET v_caja_mes = v_total_ingresos - v_total_egresos;
    
    -- ============ RESUMEN TOTAL DEL MES ============
    SELECT '==================== RESUMEN DEL MES ====================' AS '';
    
    SELECT 
        'INGRESOS TOTALES' AS Concepto,
        CONCAT('S/ ', FORMAT(v_total_ingresos, 2)) AS Monto
    UNION ALL
    SELECT 
        'EGRESOS TOTALES' AS Concepto,
        CONCAT('S/ ', FORMAT(v_total_egresos, 2)) AS Monto
    UNION ALL
    SELECT 
        '  └─ Comisiones (30%)' AS Concepto,
        CONCAT('S/ ', FORMAT(v_total_egresos_comisiones, 2)) AS Monto
    UNION ALL
    SELECT 
        '  └─ Otros Egresos' AS Concepto,
        CONCAT('S/ ', FORMAT(v_otros_egresos, 2)) AS Monto
    UNION ALL
    SELECT 
        '═══════════════════' AS Concepto,
        '═══════════════' AS Monto
    UNION ALL
    SELECT 
        'CAJA FINAL' AS Concepto,
        CONCAT('S/ ', FORMAT(v_caja_mes, 2)) AS Monto;
END//
DELIMITER ;

-- 12. VER TRABAJOS DEL MES
DELIMITER //
DROP PROCEDURE IF EXISTS sp_trabajos_del_mes//
CREATE PROCEDURE sp_trabajos_del_mes(IN p_mes INT, IN p_anio INT)
BEGIN
    SELECT 
        CASE 
            WHEN DAY(t.fecha_trabajo) <= 15 THEN 'Primera Quincena'
            ELSE 'Segunda Quincena'
        END AS Quincena,
        p.Nombre AS Persona,
        DATE_FORMAT(t.fecha_trabajo, '%d/%m/%Y') AS Fecha_Inicio,
        COUNT(h.idHistorial) AS Dias_Trabajados,
        CONCAT('S/ ', FORMAT(t.monto_total, 2)) AS Total,
        CONCAT('S/ ', FORMAT(t.pago_persona, 2)) AS 'Comisión_30%',
        CASE WHEN t.estado = 0 THEN 'Cerrado' ELSE 'Abierto' END AS Estado
    FROM Trabajo t
    INNER JOIN Persona p ON t.idPersona = p.idPersona
    LEFT JOIN HistorialTrabajo h ON t.idTrabajo = h.idTrabajo
    WHERE MONTH(t.fecha_trabajo) = p_mes 
        AND YEAR(t.fecha_trabajo) = p_anio
    GROUP BY t.idTrabajo, Quincena, p.Nombre, t.fecha_trabajo, t.monto_total, t.pago_persona, t.estado
    ORDER BY t.fecha_trabajo;
END//
DELIMITER ;

-- 13. VER HISTORIAL DE UNA PERSONA
DELIMITER //
DROP PROCEDURE IF EXISTS sp_historial_persona//
CREATE PROCEDURE sp_historial_persona(IN p_idPersona INT, IN p_mes INT, IN p_anio INT)
BEGIN
    -- Detalle diario
    SELECT 
        DATE_FORMAT(h.fecha_diaria, '%d/%m/%Y') AS Fecha,
        CONCAT('S/ ', FORMAT(h.monto_diario, 2)) AS Monto_Diario,
        t.idTrabajo,
        CASE WHEN t.estado = 0 THEN 'Cerrado' ELSE 'Abierto' END AS Estado
    FROM HistorialTrabajo h
    INNER JOIN Trabajo t ON h.idTrabajo = t.idTrabajo
    WHERE t.idPersona = p_idPersona
        AND MONTH(h.fecha_diaria) = p_mes
        AND YEAR(h.fecha_diaria) = p_anio
    ORDER BY h.fecha_diaria;
    
    -- Totales de la persona en el mes
    SELECT 
        p.Nombre,
        CONCAT('S/ ', FORMAT(SUM(t.monto_total), 2)) AS Total_Ingresado,
        CONCAT('S/ ', FORMAT(SUM(t.pago_persona), 2)) AS Total_Comision_Recibida
    FROM Trabajo t
    INNER JOIN Persona p ON t.idPersona = p.idPersona
    WHERE t.idPersona = p_idPersona
        AND MONTH(t.fecha_trabajo) = p_mes
        AND YEAR(t.fecha_trabajo) = p_anio
    GROUP BY p.Nombre;
END//
DELIMITER ;

-- =====================================================
-- TRIGGERS - GESTIÓN AUTOMÁTICA
-- =====================================================

-- Trigger para actualizar totales al insertar historial
DELIMITER //
DROP TRIGGER IF EXISTS trg_after_insert_historial//
CREATE TRIGGER trg_after_insert_historial
AFTER INSERT ON HistorialTrabajo
FOR EACH ROW
BEGIN
    CALL sp_calcular_totales_trabajo(NEW.idTrabajo);
END//
DELIMITER ;

-- Trigger para actualizar totales al modificar historial
DELIMITER //
DROP TRIGGER IF EXISTS trg_after_update_historial//
CREATE TRIGGER trg_after_update_historial
AFTER UPDATE ON HistorialTrabajo
FOR EACH ROW
BEGIN
    CALL sp_calcular_totales_trabajo(NEW.idTrabajo);
END//
DELIMITER ;

-- Trigger para actualizar totales al eliminar historial
DELIMITER //
DROP TRIGGER IF EXISTS trg_after_delete_historial//
CREATE TRIGGER trg_after_delete_historial
AFTER DELETE ON HistorialTrabajo
FOR EACH ROW
BEGIN
    CALL sp_calcular_totales_trabajo(OLD.idTrabajo);
END//
DELIMITER ;

-- Trigger para Ingresos (gestión automática de caja)
DELIMITER //
DROP TRIGGER IF EXISTS trg_after_insert_ingreso//
CREATE TRIGGER trg_after_insert_ingreso
AFTER INSERT ON Ingreso
FOR EACH ROW
BEGIN
    DECLARE v_idCaja INT;
    DECLARE v_mes INT;
    DECLARE v_anio INT;
    
    -- Gestionar caja automáticamente
    CALL sp_gestionar_caja_automatica(NEW.fecha);
    
    -- Extraer mes y año del ingreso
    SET v_mes = MONTH(NEW.fecha);
    SET v_anio = YEAR(NEW.fecha);
    
    -- Buscar la caja correspondiente
    SELECT idCaja INTO v_idCaja
    FROM Caja
    WHERE MONTH(fecha) = v_mes 
        AND YEAR(fecha) = v_anio
    LIMIT 1;
    
    -- Registrar el movimiento
    INSERT INTO Movimiento_Caja (idCaja, tipo, idIngreso, monto, descripcion)
    VALUES (v_idCaja, 'ingreso', NEW.idIngreso, NEW.monto, NEW.descripcion);
    
    -- Actualizar totales de la caja
    UPDATE Caja
    SET total_ingresos = total_ingresos + NEW.monto,
        saldo_final = saldo_final + NEW.monto
    WHERE idCaja = v_idCaja;
    
    -- Recalcular saldos posteriores
    CALL sp_recalcular_saldos_posteriores(v_idCaja);
END//
DELIMITER ;

-- Trigger para Egresos (gestión automática de caja)
DELIMITER //
DROP TRIGGER IF EXISTS trg_after_insert_egreso//
CREATE TRIGGER trg_after_insert_egreso
AFTER INSERT ON Egreso
FOR EACH ROW
BEGIN
    DECLARE v_idCaja INT;
    DECLARE v_mes INT;
    DECLARE v_anio INT;
    
    -- Gestionar caja automáticamente
    CALL sp_gestionar_caja_automatica(NEW.fecha);
    
    -- Extraer mes y año del egreso
    SET v_mes = MONTH(NEW.fecha);
    SET v_anio = YEAR(NEW.fecha);
    
    -- Buscar la caja correspondiente
    SELECT idCaja INTO v_idCaja
    FROM Caja
    WHERE MONTH(fecha) = v_mes 
        AND YEAR(fecha) = v_anio
    LIMIT 1;
    
    -- Registrar el movimiento
    INSERT INTO Movimiento_Caja (idCaja, tipo, idEgreso, monto, descripcion)
    VALUES (v_idCaja, 'egreso', NEW.idEgreso, NEW.monto, NEW.descripcion);
    
    -- Actualizar totales
    UPDATE Caja
    SET total_egresos = total_egresos + NEW.monto,
        saldo_final = saldo_final - NEW.monto
    WHERE idCaja = v_idCaja;
    
    -- Recalcular saldos posteriores
    CALL sp_recalcular_saldos_posteriores(v_idCaja);
END//
DELIMITER ;

-- =====================================================
-- VISTAS ÚTILES
-- =====================================================

-- Vista de trabajos activos
CREATE OR REPLACE VIEW vista_trabajos_activos AS
SELECT 
    t.idTrabajo,
    p.Nombre AS Persona,
    p.DNI,
    p.Celular,
    DATE_FORMAT(t.fecha_trabajo, '%d/%m/%Y') AS Fecha_Inicio,
    CONCAT('S/ ', FORMAT(t.monto_total, 2)) AS Total_Acumulado,
    CONCAT('S/ ', FORMAT(t.pago_persona, 2)) AS 'Comisión_30%_Estimada',
    COUNT(h.idHistorial) AS Dias_Registrados,
    DATEDIFF(CURDATE(), t.fecha_trabajo) AS Dias_Transcurridos
FROM Trabajo t
INNER JOIN Persona p ON t.idPersona = p.idPersona
LEFT JOIN HistorialTrabajo h ON t.idTrabajo = h.idTrabajo
WHERE t.estado = 1
GROUP BY t.idTrabajo, p.Nombre, p.DNI, p.Celular, t.fecha_trabajo, t.monto_total, t.pago_persona;

-- Vista de historial completo
CREATE OR REPLACE VIEW vista_historial_completo AS
SELECT 
    h.idHistorial,
    p.Nombre AS Persona,
    DATE_FORMAT(h.fecha_diaria, '%d/%m/%Y') AS Fecha,
    CONCAT('S/ ', FORMAT(h.monto_diario, 2)) AS Monto,
    t.idTrabajo,
    CASE WHEN t.estado = 0 THEN 'Cerrado' ELSE 'Abierto' END AS Estado_Trabajo
FROM HistorialTrabajo h
INNER JOIN Trabajo t ON h.idTrabajo = t.idTrabajo
INNER JOIN Persona p ON t.idPersona = p.idPersona
ORDER BY h.fecha_diaria DESC, p.Nombre;

-- Vista de resumen mensual
CREATE OR REPLACE VIEW vista_resumen_mensual AS
SELECT 
    YEAR(t.fecha_trabajo) AS Anio,
    MONTH(t.fecha_trabajo) AS Mes,
    CASE MONTH(t.fecha_trabajo)
        WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
        WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
        WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setiembre'
        WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
    END AS Mes_Nombre,
    COUNT(DISTINCT t.idTrabajo) AS Total_Trabajos,
    CONCAT('S/ ', FORMAT(SUM(i.monto), 2)) AS Total_Ingresos,
    CONCAT('S/ ', FORMAT(SUM(e.monto), 2)) AS Total_Egresos_Comisiones
FROM Trabajo t
LEFT JOIN Ingreso i ON t.idIngreso = i.idIngreso
LEFT JOIN Egreso e ON t.idEgreso = e.idEgreso
WHERE t.estado = 0
GROUP BY YEAR(t.fecha_trabajo), MONTH(t.fecha_trabajo)
ORDER BY Anio DESC, Mes DESC;

-- Vista de estado de cajas
CREATE OR REPLACE VIEW vista_estado_cajas AS
SELECT 
    c.idCaja,
    CONCAT(
        CASE MONTH(c.fecha)
            WHEN 1 THEN 'Enero' WHEN 2 THEN 'Febrero' WHEN 3 THEN 'Marzo'
            WHEN 4 THEN 'Abril' WHEN 5 THEN 'Mayo' WHEN 6 THEN 'Junio'
            WHEN 7 THEN 'Julio' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setiembre'
            WHEN 10 THEN 'Octubre' WHEN 11 THEN 'Noviembre' WHEN 12 THEN 'Diciembre'
        END, ' ', YEAR(c.fecha)
    ) AS Periodo,
    CONCAT('S/ ', FORMAT(c.saldo_inicial, 2)) AS Saldo_Inicial,
    CONCAT('S/ ', FORMAT(c.total_ingresos, 2)) AS Total_Ingresos,
    CONCAT('S/ ', FORMAT(c.total_egresos, 2)) AS Total_Egresos,
    CONCAT('S/ ', FORMAT(c.saldo_final, 2)) AS Saldo_Final,
    CASE WHEN c.estado = 1 THEN 'ABIERTA' ELSE 'CERRADA' END AS Estado,
    (SELECT COUNT(*) FROM Movimiento_Caja WHERE idCaja = c.idCaja) AS Total_Movimientos
FROM Caja c
ORDER BY c.fecha;

-- Vista de movimientos recientes
CREATE OR REPLACE VIEW vista_movimientos_recientes AS
SELECT 
    mc.idMovimiento,
    c.fecha AS Fecha_Caja,
    UPPER(mc.tipo) AS Tipo,
    CONCAT('S/ ', FORMAT(mc.monto, 2)) AS Monto,
    mc.descripcion AS Descripción,
    DATE_FORMAT(mc.fecha_movimiento, '%d/%m/%Y %H:%i') AS Fecha_Movimiento
FROM Movimiento_Caja mc
INNER JOIN Caja c ON mc.idCaja = c.idCaja
ORDER BY mc.fecha_movimiento DESC
LIMIT 50;

-- =====================================================
-- DATOS INICIALES DEL SISTEMA
-- =====================================================

-- Insertar roles
INSERT INTO Rol (Nombre) VALUES 
('Administrador'),
('Contador'),
('Operador');

-- Insertar permisos
INSERT INTO Permiso (Nombre, Descripcion) VALUES 
('Gestionar Trabajos', 'Crear, editar y cerrar trabajos'),
('Ver Reportes', 'Visualizar reportes financieros'),
('Gestionar Egresos', 'Registrar gastos operativos'),
('Gestionar Usuarios', 'Administrar usuarios del sistema'),
('Gestionar Caja', 'Administrar cajas y movimientos');

-- Asignar permisos a roles
INSERT INTO RolPermiso (id_rol, id_permiso) VALUES 
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),  -- Administrador: todos
(2, 1), (2, 2), (2, 3), (2, 5),           -- Contador: trabajos, reportes, egresos, caja
(3, 1), (3, 2);                           -- Operador: trabajos y reportes

-- Insertar usuario administrador (password: admin123 - cambiar en producción)
INSERT INTO Usuario (nombre, DNI, celular, username, password, id_rol) VALUES 
('Administrador Sistema', '12345678', '987654321', 'admin', SHA2('admin123', 256), 1);

-- =====================================================
-- DATOS DE EJEMPLO (Agosto 2025)
-- =====================================================

-- Insertar personas
INSERT INTO Persona (Nombre, DNI, Celular) VALUES 
('Pamela Purisaca', '76543210', '987111111'),
('Yuri Rivas', '76543211', '987222222'),
('Jerson Montenegro', '76543212', '987333333'),
('Nixon Díaz', '76543213', '987444444');

-- PRIMERA QUINCENA DE AGOSTO

-- Persona 1: Pamela Purisaca
INSERT INTO Trabajo (idPersona, fecha_trabajo) VALUES (1, '2025-08-01');
SET @trabajo1 = LAST_INSERT_ID();

INSERT INTO HistorialTrabajo (idTrabajo, fecha_diaria, monto_diario) VALUES
(@trabajo1, '2025-08-01', 780.00),
(@trabajo1, '2025-08-05', 745.00),
(@trabajo1, '2025-08-07', 1100.00),
(@trabajo1, '2025-08-09', 735.00),
(@trabajo1, '2025-08-11', 1090.00),
(@trabajo1, '2025-08-13', 945.00),
(@trabajo1, '2025-08-15', 340.00);

-- Persona 2: Yuri Rivas
INSERT INTO Trabajo (idPersona, fecha_trabajo) VALUES (2, '2025-08-02');
SET @trabajo2 = LAST_INSERT_ID();

INSERT INTO HistorialTrabajo (idTrabajo, fecha_diaria, monto_diario) VALUES
(@trabajo2, '2025-08-02', 755.00),
(@trabajo2, '2025-08-04', 940.00),
(@trabajo2, '2025-08-06', 390.00),
(@trabajo2, '2025-08-08', 965.00),
(@trabajo2, '2025-08-10', 10.00),
(@trabajo2, '2025-08-12', 735.00),
(@trabajo2, '2025-08-14', 980.00),
(@trabajo2, '2025-08-15', 340.00);

-- Cerrar trabajos de primera quincena
CALL sp_cerrar_trabajo(@trabajo1, 'Cobranza Primera Quincena Agosto', 'Comisión 30%', '001');
CALL sp_cerrar_trabajo(@trabajo2, 'Cobranza Primera Quincena Agosto', 'Comisión 30%', '002');

-- SEGUNDA QUINCENA DE AGOSTO

-- Persona 3: Jerson Montenegro
INSERT INTO Trabajo (idPersona, fecha_trabajo) VALUES (3, '2025-08-16');
SET @trabajo3 = LAST_INSERT_ID();

INSERT INTO HistorialTrabajo (idTrabajo, fecha_diaria, monto_diario) VALUES
(@trabajo3, '2025-08-16', 545.00),
(@trabajo3, '2025-08-18', 645.00),
(@trabajo3, '2025-08-20', 520.00),
(@trabajo3, '2025-08-22', 655.00),
(@trabajo3, '2025-08-26', 865.00),
(@trabajo3, '2025-08-28', 770.00),
(@trabajo3, '2025-08-30', 730.00);

-- Persona 4: Nixon Díaz
INSERT INTO Trabajo (idPersona, fecha_trabajo) VALUES (4, '2025-08-17');
SET @trabajo4 = LAST_INSERT_ID();

INSERT INTO HistorialTrabajo (idTrabajo, fecha_diaria, monto_diario) VALUES
(@trabajo4, '2025-08-17', 5.00),
(@trabajo4, '2025-08-19', 605.00),
(@trabajo4, '2025-08-21', 820.00),
(@trabajo4, '2025-08-23', 650.00),
(@trabajo4, '2025-08-25', 810.00),
(@trabajo4, '2025-08-27', 935.00),
(@trabajo4, '2025-08-29', 495.00);

-- Cerrar trabajos de segunda quincena
CALL sp_cerrar_trabajo(@trabajo3, 'Cobranza Segunda Quincena Agosto', 'Comisión 30%', '003');
CALL sp_cerrar_trabajo(@trabajo4, 'Cobranza Segunda Quincena Agosto', 'Comisión 30%', '004');

-- OTROS EGRESOS DE AGOSTO
CALL sp_registrar_egreso_operativo('2025-08-02', 60.00, 'Compra de Gasolina (Agente Municipal)', '012546');
CALL sp_registrar_egreso_operativo('2025-08-09', 6.60, 'Pago energía Posta Médica', '0309');
CALL sp_registrar_egreso_operativo('2025-08-10', 57.00, 'Pago por Aceite y mano de Obra Carguera (Juan L)', '051');
CALL sp_registrar_egreso_operativo('2025-08-11', 18.00, 'Pago por combustible (Agente Municipal)', '052');
CALL sp_registrar_egreso_operativo('2025-08-12', 11.70, 'Compra de Papel Fotocopia', '0452568');
CALL sp_registrar_egreso_operativo('2025-08-12', 60.00, 'Compra de Gasolina (Agente Municipal)', '3156');
CALL sp_registrar_egreso_operativo('2025-08-13', 280.00, 'Pago por regado de Carretera (Santy R)', '053');
CALL sp_registrar_egreso_operativo('2025-08-14', 133.20, 'Compra cable, cajas de luz', '03269');
CALL sp_registrar_egreso_operativo('2025-08-19', 60.00, 'Compra de Gasolina (Agente Municipal)', '12640');
CALL sp_registrar_egreso_operativo('2025-08-24', 240.00, 'Pago por regado de Carretera (Alex)', '057');
CALL sp_registrar_egreso_operativo('2025-08-25', 60.00, 'Compra de Gasolina (Agente Municipal)', '12692');
CALL sp_registrar_egreso_operativo('2025-08-27', 240.00, 'Pago por regado de Carretera (Santy R)', '058');
CALL sp_registrar_egreso_operativo('2025-08-27', 28.00, 'Compra Selenio Carguera (Juan L)', '059');
CALL sp_registrar_egreso_operativo('2025-08-31', 300.00, 'Pago por mantenimiento de parque (José María)', '061');

-- =====================================================
-- CONSULTAS ÚTILES
-- =====================================================

-- Ver trabajos activos
-- SELECT * FROM vista_trabajos_activos;

-- Ver historial completo
-- SELECT * FROM vista_historial_completo;

-- Ver resumen mensual
-- SELECT * FROM vista_resumen_mensual;

-- Ver estado de cajas
-- SELECT * FROM vista_estado_cajas;

-- Ver todas las cajas
-- CALL sp_ver_todas_las_cajas();

-- Generar reporte quincenal
-- CALL sp_reporte_quincenal(8, 2025, 'primera');

-- Generar reporte mensual
-- CALL sp_reporte_mensual(8, 2025);

-- Ver trabajos del mes
-- CALL sp_trabajos_del_mes(8, 2025);

-- Ver historial de una persona
-- CALL sp_historial_persona(1, 8, 2025);

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================
