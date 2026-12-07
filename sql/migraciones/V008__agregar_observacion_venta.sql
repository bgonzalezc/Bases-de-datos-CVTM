-- V008: agregar una observación a la venta (ejemplo de migración, Solemne 2, sección XIII.H)
-- Antes de aplicarla: respaldo completo y prueba sobre una copia restaurada.
USE veterinaria_db;
ALTER TABLE Venta ADD COLUMN Observacion VARCHAR(255) NULL, ALGORITHM = INSTANT;
