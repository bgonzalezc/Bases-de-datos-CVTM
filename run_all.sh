#!/usr/bin/env bash
# Crea la base completa del CVTM: estructura, restricciones, datos de prueba,
# SQL avanzado (vistas y vista materializada) y seguridad (roles y usuarios).
# Uso: ./run_all.sh [usuario]   (pide la contraseña por consola en cada script)
# No ejecuta 05, 08 ni 09: esos scripts usan sus propios datos sobre una base recién creada.
set -euo pipefail
USER_DB="${1:-root}"
cd "$(dirname "$0")/sql"
for f in 01_ddl_tablas.sql 02_ddl_restricciones.sql 03_datos_prueba.sql 06_sql_avanzado.sql 07_seguridad.sql; do
  echo ">> Ejecutando $f"
  mysql -u "$USER_DB" -p < "$f"
done
echo "Listo. Consultas de verificación y reportes en sql/04_consultas_verificacion.sql"
