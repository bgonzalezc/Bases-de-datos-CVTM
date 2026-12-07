-- CVTM | 07: seguridad, roles y privilegios | MySQL 8.0
-- Implementa la matriz Actor × Tabla de la Solemne 2 (sección XIII) con mínimo privilegio:
--  * Nadie tiene DELETE en tablas transaccionales; una cita se cancela cambiando su Estado.
--  * Privilegios por columna cuando el rol solo debe cambiar un dato.
--  * Cliente y Proveedor no son usuarios de la base.
-- Requiere 01, 02 y 06 (las vistas y la base veterinaria_dw). Ejecutar con un usuario administrador.
USE veterinaria_db;

-- ==========================================================================
-- Roles
-- ==========================================================================
CREATE ROLE 'rol_veterinario', 'rol_recepcionista', 'rol_cajero', 'rol_encargado_tienda',
            'rol_administrador', 'rol_auxiliar_vet', 'rol_integracion_lectura';

-- ==========================================================================
-- Privilegios por rol
-- ==========================================================================
-- Veterinario
GRANT SELECT ON veterinaria_db.Cliente               TO 'rol_veterinario';
GRANT SELECT ON veterinaria_db.Mascota               TO 'rol_veterinario';
GRANT SELECT ON veterinaria_db.Historial_Responsable TO 'rol_veterinario';
GRANT SELECT ON veterinaria_db.Cita                  TO 'rol_veterinario';
GRANT UPDATE (Estado) ON veterinaria_db.Cita         TO 'rol_veterinario';
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Ficha_Medica TO 'rol_veterinario';
GRANT SELECT ON veterinaria_db.Veterinario           TO 'rol_veterinario';
GRANT SELECT ON veterinaria_db.Prestacion            TO 'rol_veterinario';
GRANT SELECT ON veterinaria_db.Producto              TO 'rol_veterinario';


-- Recepcionista
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Cliente TO 'rol_recepcionista';
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Mascota TO 'rol_recepcionista';
GRANT SELECT, INSERT ON veterinaria_db.Historial_Responsable TO 'rol_recepcionista';
GRANT UPDATE (Fecha_Fin) ON veterinaria_db.Historial_Responsable TO 'rol_recepcionista';
GRANT SELECT ON veterinaria_db.Cita TO 'rol_recepcionista';
GRANT INSERT (Fecha_Hora, Estado, ID_Mascota, Rut_Veterinario)
      ON veterinaria_db.Cita TO 'rol_recepcionista';
GRANT UPDATE (Fecha_Hora, Estado, ID_Mascota, Rut_Veterinario)
      ON veterinaria_db.Cita TO 'rol_recepcionista';
GRANT SELECT ON veterinaria_db.Veterinario TO 'rol_recepcionista';
GRANT SELECT ON veterinaria_db.Prestacion  TO 'rol_recepcionista';
GRANT SELECT ON veterinaria_db.Producto    TO 'rol_recepcionista';


-- Cajero
GRANT SELECT ON veterinaria_db.Cliente     TO 'rol_cajero';
GRANT SELECT ON veterinaria_db.Prestacion  TO 'rol_cajero';
GRANT SELECT ON veterinaria_db.Producto    TO 'rol_cajero';
GRANT SELECT ON veterinaria_db.Cajero      TO 'rol_cajero';
GRANT UPDATE (Stock) ON veterinaria_db.Producto TO 'rol_cajero';
GRANT SELECT, INSERT ON veterinaria_db.Venta              TO 'rol_cajero';
GRANT SELECT, INSERT ON veterinaria_db.Detalle_Venta      TO 'rol_cajero';
GRANT SELECT, INSERT ON veterinaria_db.Detalle_Prestacion TO 'rol_cajero';
GRANT INSERT (ID_Producto, Tipo_Movimiento, Cantidad, Fecha_Movimiento)
      ON veterinaria_db.Inventario TO 'rol_cajero';


-- Encargado de tienda
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Producto  TO 'rol_encargado_tienda';
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Proveedor TO 'rol_encargado_tienda';
GRANT SELECT, INSERT         ON veterinaria_db.Inventario TO 'rol_encargado_tienda';


-- Administrador
GRANT SELECT ON veterinaria_db.Cliente               TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Mascota               TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Historial_Responsable TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Cita                  TO 'rol_administrador';
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Veterinario TO 'rol_administrador';
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Cajero      TO 'rol_administrador';
GRANT SELECT, INSERT, UPDATE ON veterinaria_db.Prestacion  TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Producto              TO 'rol_administrador';
GRANT UPDATE (Precio_Unitario) ON veterinaria_db.Producto TO 'rol_administrador';
GRANT SELECT, INSERT, UPDATE, DELETE ON veterinaria_db.Proveedor TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Inventario            TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Venta                 TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Detalle_Venta         TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.Detalle_Prestacion    TO 'rol_administrador';


-- Auxiliar veterinario (Solo Lectura)
GRANT SELECT ON veterinaria_db.Mascota      TO 'rol_auxiliar_vet';
GRANT SELECT ON veterinaria_db.Cita         TO 'rol_auxiliar_vet';
GRANT SELECT ON veterinaria_db.Ficha_Medica TO 'rol_auxiliar_vet';


-- Integración con SuperTienda (solo lectura sobre vistas)
GRANT SELECT ON veterinaria_db.v_venta_resumen            TO 'rol_integracion_lectura';
GRANT SELECT ON veterinaria_db.v_stock_critico            TO 'rol_integracion_lectura';
GRANT SELECT ON veterinaria_dw.mv_ingresos_mensuales      TO 'rol_integracion_lectura';


-- Vistas de uso interno
GRANT SELECT ON veterinaria_db.v_agenda_clinica TO 'rol_veterinario', 'rol_recepcionista',
                                                   'rol_auxiliar_vet', 'rol_administrador';
GRANT SELECT ON veterinaria_db.v_venta_resumen  TO 'rol_administrador';
GRANT SELECT ON veterinaria_db.v_stock_critico  TO 'rol_encargado_tienda', 'rol_administrador';
GRANT SELECT ON veterinaria_dw.mv_ingresos_mensuales TO 'rol_administrador';

-- ==========================================================================
-- Usuarios: la clave expira en el primer inicio de sesión y la cuenta se bloquea tras 5 intentos fallidos.
-- Las claves son temporales: cada persona define la suya al entrar por primera vez.
-- ==========================================================================
CREATE USER 'usr_vet01'@'localhost' IDENTIFIED BY 'Cambiar#Vet01'
    PASSWORD EXPIRE FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'rol_veterinario' TO 'usr_vet01'@'localhost';
SET DEFAULT ROLE 'rol_veterinario' TO 'usr_vet01'@'localhost';

CREATE USER 'usr_recep01'@'localhost' IDENTIFIED BY 'Cambiar#Recep01'
    PASSWORD EXPIRE FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'rol_recepcionista' TO 'usr_recep01'@'localhost';
SET DEFAULT ROLE 'rol_recepcionista' TO 'usr_recep01'@'localhost';

CREATE USER 'usr_caja01'@'localhost' IDENTIFIED BY 'Cambiar#Caja01'
    PASSWORD EXPIRE FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'rol_cajero' TO 'usr_caja01'@'localhost';
SET DEFAULT ROLE 'rol_cajero' TO 'usr_caja01'@'localhost';

CREATE USER 'usr_tienda01'@'localhost' IDENTIFIED BY 'Cambiar#Tienda01'
    PASSWORD EXPIRE FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'rol_encargado_tienda' TO 'usr_tienda01'@'localhost';
SET DEFAULT ROLE 'rol_encargado_tienda' TO 'usr_tienda01'@'localhost';

CREATE USER 'usr_admin01'@'localhost' IDENTIFIED BY 'Cambiar#Admin01'
    PASSWORD EXPIRE FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'rol_administrador' TO 'usr_admin01'@'localhost';
SET DEFAULT ROLE 'rol_administrador' TO 'usr_admin01'@'localhost';

CREATE USER 'usr_aux01'@'localhost' IDENTIFIED BY 'Cambiar#Aux01'
    PASSWORD EXPIRE FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1;
GRANT 'rol_auxiliar_vet' TO 'usr_aux01'@'localhost';
SET DEFAULT ROLE 'rol_auxiliar_vet' TO 'usr_aux01'@'localhost';


-- ==========================================================================
-- Pruebas de privilegios (ejecutar cada una en una conexión de Workbench con el usuario indicado)
-- ERROR 1142 = comando denegado sobre la tabla; ERROR 1143 = comando denegado sobre una columna.
-- ==========================================================================

-- SEG1 | usr_vet01    | esperado: ERROR 1142
-- DELETE FROM Cita WHERE N_Cita = 1;
-- SEG2 | usr_vet01    | esperado: ERROR 1143 y luego 1 fila afectada
-- UPDATE Cita SET Fecha_Hora = '2026-10-20 12:00:00' WHERE N_Cita = 1;
-- UPDATE Cita SET Estado = 'atendida' WHERE N_Cita = 1;
-- SEG3 | usr_recep01  | esperado: ERROR 1143
-- UPDATE Historial_Responsable SET Rut_Cliente = '18.734.902-5' WHERE ID_Historial = 1;
-- SEG4 | usr_recep01  | esperado: ERROR 1142
-- SELECT Diagnostico FROM Ficha_Medica;
-- SEG5 | usr_admin01  | esperado: ERROR 1142
-- SELECT Diagnostico FROM Ficha_Medica;
-- SEG6 | usr_tienda01 | esperado: 1 fila afectada y luego ERROR 1142
-- INSERT INTO Inventario (ID_Producto, Tipo_Movimiento, Cantidad, Fecha_Movimiento) VALUES (1, 'entrada', 10, NOW());
-- UPDATE Inventario SET Cantidad = 5 WHERE ID_Movimiento = 1;
-- SEG7 | usr_aux01    | esperado: ERROR 1142
-- INSERT INTO Ficha_Medica (Diagnostico, Fecha_Registro, N_Cita, Rut_Veterinario) VALUES ('Prueba', CURDATE(), 3, '14.890.123-4');
-- SEG8 | usr_admin01  | esperado: ERROR 1143 y luego 1 fila afectada
-- UPDATE Producto SET Stock = 100 WHERE ID_Producto = 1;
-- UPDATE Producto SET Precio_Unitario = 33000 WHERE ID_Producto = 1;
