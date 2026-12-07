-- CVTM | 08: transacciones, ACID, concurrencia y MVCC | MySQL 8.0
-- Pruebas F.1, F.2, H.1 y H.2 de la Solemne 2 (secciones X.F a X.H).
-- Usa los datos de 05_pruebas_restricciones.sql: producto 2 (Antiparasitario, $8.000, stock 30).
USE veterinaria_db;

-- ==========================================================================
-- F.1 Venta en una transacción: venta, detalle, salida de inventario y descuento de stock (30 -> 28)
-- ==========================================================================

SELECT ID_Producto, Nombre_Producto, Stock FROM Producto WHERE ID_Producto = 2;   -- antes: 30

START TRANSACTION;
SELECT Stock FROM Producto WHERE ID_Producto = 2 FOR UPDATE;   -- bloquea la fila del producto

INSERT INTO Venta (Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, Rut_Cajero)
VALUES (CURDATE(), 16000, 'Efectivo', '22222222-2', '16111111-1');
SET @venta = LAST_INSERT_ID();
INSERT INTO Detalle_Venta (ID_Venta, ID_Producto, Cantidad, Subtotal) VALUES (@venta, 2, 2, 16000);

SAVEPOINT antes_del_stock;
UPDATE Producto SET Stock = Stock - 20 WHERE ID_Producto = 2;   -- descuento equivocado
ROLLBACK TO SAVEPOINT antes_del_stock;                          -- se deshace solo el descuento

UPDATE Producto SET Stock = Stock - 2 WHERE ID_Producto = 2;
INSERT INTO Inventario (ID_Producto, Tipo_Movimiento, Cantidad, Fecha_Movimiento)
VALUES (2, 'salida', 2, NOW());
COMMIT;

SELECT ID_Producto, Nombre_Producto, Stock FROM Producto WHERE ID_Producto = 2;   -- después: 28

-- ==========================================================================
-- F.2 ROLLBACK completo (28 -> 25 temporal -> 28)
-- ==========================================================================

START TRANSACTION;
UPDATE Producto SET Stock = 25 WHERE ID_Producto = 2;
SELECT Stock FROM Producto WHERE ID_Producto = 2;   -- 25 dentro de la transacción
ROLLBACK;
SELECT Stock FROM Producto WHERE ID_Producto = 2;   -- 28: el cambio se deshizo

-- ==========================================================================
-- H.1 REPEATABLE READ y MVCC (dos conexiones: Sesión A y Sesión B)
-- Ejecutar cada bloque en la conexión indicada, en el orden numerado.
-- ==========================================================================

-- [1] Sesión A
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT Stock FROM Producto WHERE ID_Producto = 2;   -- 28

-- [2] Sesión B
UPDATE Producto SET Stock = Stock + 1 WHERE ID_Producto = 2;
COMMIT;                                             -- queda en 29

-- [3] Sesión A
SELECT Stock FROM Producto WHERE ID_Producto = 2;   -- sigue viendo 28 (misma instantánea MVCC)
COMMIT;
SELECT Stock FROM Producto WHERE ID_Producto = 2;   -- 29

-- [4] Sesión B: restaurar
UPDATE Producto SET Stock = 28 WHERE ID_Producto = 2;
COMMIT;

-- ==========================================================================
-- H.2 READ COMMITTED y lectura no repetible (dos conexiones)
-- ==========================================================================

-- [1] Sesión A
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT Stock FROM Producto WHERE ID_Producto = 2;   -- 28

-- [2] Sesión B
UPDATE Producto SET Stock = 29 WHERE ID_Producto = 2;
COMMIT;

-- [3] Sesión A
SELECT Stock FROM Producto WHERE ID_Producto = 2;   -- 29: lectura no repetible
COMMIT;

-- [4] Sesión B: restaurar
UPDATE Producto SET Stock = 28 WHERE ID_Producto = 2;
COMMIT;

-- [5] Ambas sesiones: volver al nivel por defecto de InnoDB
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
