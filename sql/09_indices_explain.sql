-- CVTM | 09: índices y EXPLAIN antes y después | MySQL 8.0
-- Pruebas I.1 a I.3 de la Solemne 2 (sección X.I). Usa los datos de 05_pruebas_restricciones.sql.
USE veterinaria_db;

-- ==========================================================================
-- I.1 EXPLAIN antes de crear el índice (esperado: type = ALL, sin índice)
-- ==========================================================================

EXPLAIN SELECT * FROM Producto WHERE Nombre_Producto = 'Antiparasitario';

-- ==========================================================================
-- I.2 Crear el índice
-- ==========================================================================

CREATE INDEX idx_producto_nombre ON Producto (Nombre_Producto);

-- ==========================================================================
-- I.3 EXPLAIN después de crear el índice (esperado: type = ref, key = idx_producto_nombre)
-- ==========================================================================

EXPLAIN SELECT * FROM Producto WHERE Nombre_Producto = 'Antiparasitario';
-- Las filas estimadas bajan de 4 a 1; es una estimación del optimizador, no una medida de tiempo.

-- ==========================================================================
-- I.5 Índices propuestos (no se crean en este script)
-- ==========================================================================

-- Compuesto: agenda diaria de cada veterinario.
-- CREATE INDEX idx_cita_vet_fecha ON Cita (Rut_Veterinario, Fecha_Hora);
-- Cubriente: agenda con el estado de cada cita sin leer las filas de Cita.
-- CREATE INDEX idx_cita_vet_fecha_estado ON Cita (Rut_Veterinario, Fecha_Hora, Estado);
