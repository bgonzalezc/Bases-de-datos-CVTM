-- CVTM | 04: verificación del servidor, consultas de comprobación y 10 reportes de gestión | MySQL 8.0
-- Requiere 01, 02 y 03. Corresponde a las secciones VIII y IX de la Solemne 2.
USE veterinaria_db;

-- ==========================================================================
-- Verificación del servidor y del esquema
-- ==========================================================================
SELECT VERSION();
SHOW TABLES;   -- 14 tablas
DESCRIBE Cliente;
DESCRIBE Veterinario;
DESCRIBE Cajero;
DESCRIBE Proveedor;
DESCRIBE Mascota;
DESCRIBE Historial_Responsable;
DESCRIBE Prestacion;
DESCRIBE Producto;
DESCRIBE Cita;
DESCRIBE Ficha_Medica;
DESCRIBE Venta;
DESCRIBE Inventario;
DESCRIBE Detalle_Venta;
DESCRIBE Detalle_Prestacion;

-- Restricciones registradas. Esperado: 15 CHECK, 16 FOREIGN KEY, 14 PRIMARY KEY y 2 UNIQUE.
SELECT CONSTRAINT_TYPE, COUNT(*)
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'veterinaria_db'
GROUP BY CONSTRAINT_TYPE;

-- ==========================================================================
-- Consultas de comprobación (Result 1 a Result 3)
-- ==========================================================================
-- Citas con su mascota, su dueño y el veterinario a cargo
SELECT ci.N_Cita, ci.Fecha_Hora, ci.Estado, m.Nombre AS Mascota,
       c.Nombre AS Dueno, v.Nombre AS Veterinario
FROM Cita ci
JOIN Mascota m ON m.ID_Mascota = ci.ID_Mascota
JOIN Cliente c ON c.Rut_Cliente = m.Rut_Cliente
JOIN Veterinario v ON v.Rut_Veterinario = ci.Rut_Veterinario
ORDER BY ci.Fecha_Hora;

-- Fichas médicas con la mascota atendida y el veterinario que firma
SELECT f.ID_Ficha, m.Nombre AS Mascota, f.Diagnostico,
       v.Nombre AS Veterinario, f.Fecha_Registro
FROM Ficha_Medica f
JOIN Cita ci ON ci.N_Cita = f.N_Cita
JOIN Mascota m ON m.ID_Mascota = ci.ID_Mascota
JOIN Veterinario v ON v.Rut_Veterinario = f.Rut_Veterinario;

-- Ventas con su cliente y los totales de productos y prestaciones
SELECT v.ID_Venta, v.Fecha_Pago, c.Nombre AS Cliente, v.Monto_Venta,
       (SELECT SUM(Subtotal) FROM Detalle_Venta dv
        WHERE dv.ID_Venta = v.ID_Venta) AS Total_Productos,
       (SELECT SUM(Subtotal) FROM Detalle_Prestacion dp
        WHERE dp.ID_Venta = v.ID_Venta) AS Total_Prestaciones
FROM Venta v
LEFT JOIN Cliente c ON c.Rut_Cliente = v.Rut_Cliente;

-- ==========================================================================
-- Reportes de gestión
-- ==========================================================================

-- Reporte 1. Muestra cuántas citas tiene cada veterinario según su estado.
SELECT v.Nombre AS Veterinario, ci.Estado, COUNT(*) AS Cantidad
FROM Cita ci
JOIN Veterinario v ON v.Rut_Veterinario = ci.Rut_Veterinario
GROUP BY v.Nombre, ci.Estado
ORDER BY v.Nombre, ci.Estado;

-- Reporte 2. Entrega el historial clínico de cada mascota: fecha de la atención, diagnóstico, tratamiento y
-- veterinario.
SELECT m.Nombre AS Mascota, ci.Fecha_Hora, f.Diagnostico,
f.Tratamiento, v.Nombre AS Veterinario
FROM Mascota m
JOIN Cita ci ON ci.ID_Mascota = m.ID_Mascota
JOIN Ficha_Medica f ON f.N_Cita = ci.N_Cita
JOIN Veterinario v ON v.Rut_Veterinario = f.Rut_Veterinario
ORDER BY m.Nombre, ci.Fecha_Hora;

-- Reporte 3. Resume las ventas de cada cajero por día: cantidad de ventas y monto total.
SELECT ca.Nombre AS Cajero, v.Fecha_Pago, COUNT(*) AS Ventas,
SUM(v.Monto_Venta) AS Total
FROM Venta v
JOIN Cajero ca ON ca.Rut_Cajero = v.Rut_Cajero
GROUP BY ca.Nombre, v.Fecha_Pago
ORDER BY v.Fecha_Pago, ca.Nombre;

-- Reporte 4. Lista los productos con 20 unidades o menos o que vencen dentro de 60 dias desde la fecha de consulta (10/10/2026).
-- Son los mismos umbrales de la vista v_stock_critico.
SELECT ID_Producto, Nombre_Producto, Stock, Fecha_Vencimiento
FROM Producto
WHERE Stock <= 20 OR Fecha_Vencimiento <= DATE_ADD('2026-10-10', INTERVAL 60 DAY)
ORDER BY Fecha_Vencimiento;

-- Reporte 5. Muestra cuántas veces se cobró cada prestación y cuánto ingreso generó, de mayor a menor.
SELECT pr.Nombre_Prestacion, SUM(dp.Cantidad) AS Veces,
SUM(dp.Subtotal) AS Ingresos
FROM Detalle_Prestacion dp
JOIN Prestacion pr ON pr.ID_Prestacion = dp.ID_Prestacion
GROUP BY pr.ID_Prestacion, pr.Nombre_Prestacion
ORDER BY Ingresos DESC;

-- Reporte 6. Muestra cuántas mascotas tiene cada cliente y sus nombres.
SELECT c.Nombre AS Cliente, COUNT(m.ID_Mascota) AS Mascotas,
GROUP_CONCAT(m.Nombre ORDER BY m.Nombre SEPARATOR ', ') AS Nombres
FROM Cliente c
LEFT JOIN Mascota m ON m.Rut_Cliente = c.Rut_Cliente
GROUP BY c.Rut_Cliente, c.Nombre
ORDER BY Mascotas DESC, c.Nombre;

-- Reporte 7. Muestra las citas agendadas para una fecha determinada, indicando el estado de la cita, la
-- mascota, su dueño responsable y el médico veterinario asignado.
SELECT 
    ci.N_Cita,
    ci.Fecha_Hora,
    ci.Estado,
    m.Nombre AS Mascota,
    c.Nombre AS Cliente,
    v.Nombre AS Veterinario
FROM Cita ci
JOIN Mascota m ON m.ID_Mascota = ci.ID_Mascota
JOIN Cliente c ON c.Rut_Cliente = m.Rut_Cliente
JOIN Veterinario v ON v.Rut_Veterinario = ci.Rut_Veterinario
ORDER BY ci.Fecha_Hora;

-- Reporte 8. Verifica la ocupación de bloques horarios de un médico veterinario para evitar colisiones de
-- agenda utilizando la columna generada Bloque_Activo.
SELECT v.Rut_Veterinario, v.Nombre AS Veterinario, ci.N_Cita,
       ci.Fecha_Hora, ci.Estado, ci.Bloque_Activo, m.Nombre AS Mascota
FROM Cita ci
JOIN Veterinario v ON v.Rut_Veterinario = ci.Rut_Veterinario
JOIN Mascota m ON m.ID_Mascota = ci.ID_Mascota
WHERE ci.Bloque_Activo IS NOT NULL
ORDER BY ci.Bloque_Activo, v.Nombre;

-- Reporte 9. Desglosa las ventas asociadas a cada cliente junto con los productos comerciales
-- (Detalle_Venta) y prestaciones clínicas (Detalle_Prestacion) cobradas en cada transacción,
-- permitiendo auditar la trazabilidad del monto total pagado.
SELECT c.Rut_Cliente, c.Nombre AS Cliente, v.ID_Venta, v.Fecha_Pago, v.Forma_Pago,
       p.Nombre_Producto AS Producto, dv.Cantidad AS Cant_Prod, dv.Subtotal AS Subtotal_Prod,
       pr.Nombre_Prestacion AS Prestacion, dp.Subtotal AS Subtotal_Prest,
       v.Monto_Venta AS Total_Venta
FROM Venta v
LEFT JOIN Cliente c ON c.Rut_Cliente = v.Rut_Cliente
LEFT JOIN Detalle_Venta dv ON dv.ID_Venta = v.ID_Venta
LEFT JOIN Producto p ON p.ID_Producto = dv.ID_Producto
LEFT JOIN Detalle_Prestacion dp ON dp.ID_Venta = v.ID_Venta
LEFT JOIN Prestacion pr ON pr.ID_Prestacion = dp.ID_Prestacion
ORDER BY v.Fecha_Pago, v.ID_Venta;

-- Reporte 10a. Abastecimiento de inventario por proveedor (entradas).
SELECT pr.Rut_Proveedor, pr.Nombre_Proveedor AS Proveedor,
       p.Nombre_Producto AS Producto, i.Tipo_Movimiento,
       i.Cantidad, i.Fecha_Movimiento
FROM Inventario i
JOIN Producto p ON p.ID_Producto = i.ID_Producto
JOIN Proveedor pr ON pr.Rut_Proveedor = i.Rut_Proveedor
WHERE i.Tipo_Movimiento = 'entrada'
ORDER BY i.Fecha_Movimiento;

-- Reporte 10b. Trazabilidad del historial de responsables de cada mascota.
SELECT m.ID_Mascota, m.Nombre AS Mascota, c.Rut_Cliente,
       c.Nombre AS Cliente_Responsable, h.Fecha_Inicio, h.Fecha_Fin,
       IF(h.Fecha_Fin IS NULL, 'Vigente', 'Histórico') AS Estado_Tenencia
FROM Historial_Responsable h
JOIN Mascota m ON m.ID_Mascota = h.ID_Mascota
JOIN Cliente c ON c.Rut_Cliente = h.Rut_Cliente
ORDER BY m.ID_Mascota, h.Fecha_Inicio;
