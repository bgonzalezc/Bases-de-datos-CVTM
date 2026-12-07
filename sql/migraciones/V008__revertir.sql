-- V008 inverso: deshace V008__agregar_observacion_venta.sql
USE veterinaria_db;
ALTER TABLE Venta DROP COLUMN Observacion;
