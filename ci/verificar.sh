#!/usr/bin/env bash
# Ejecuta todos los scripts del CVTM en el orden documentado y verifica los resultados.
# Uso: MYSQL="mysql -h127.0.0.1 -uroot -proot" ./ci/verificar.sh
set -euo pipefail
MYSQL="${MYSQL:-mysql -uroot}"
cd "$(dirname "$0")/../sql"
run() { echo "::group::$1"; $MYSQL < "$1"; echo "::endgroup::"; }

echo "== Parte 1: base completa (como run_all.sh) + consultas =="
for f in 01_ddl_tablas.sql 02_ddl_restricciones.sql 03_datos_prueba.sql \
         04_consultas_verificacion.sql 06_sql_avanzado.sql 07_seguridad.sql; do run "$f"; done

usuarios="$($MYSQL -N -e "SELECT COUNT(*) FROM mysql.user WHERE user LIKE 'rol\\_%' OR user LIKE 'usr\\_%'")"
[[ "$usuarios" -eq 13 ]] || { echo "::error::Se esperaban 7 roles y 6 usuarios; hay $usuarios"; exit 1; }
echo "OK: 7 roles y 6 usuarios creados"

echo "== Parte 2: migración V008 de ida y vuelta =="
run migraciones/V008__agregar_observacion_venta.sql
$MYSQL -N -e "SHOW COLUMNS FROM veterinaria_db.Venta LIKE 'Observacion'" | grep -q Observacion
run migraciones/V008__revertir.sql
test -z "$($MYSQL -N -e "SHOW COLUMNS FROM veterinaria_db.Venta LIKE 'Observacion'")"

echo "== Parte 3: pruebas de restricciones sobre una base recién creada =="
$MYSQL -e "DROP DATABASE IF EXISTS veterinaria_db; DROP DATABASE IF EXISTS veterinaria_dw;"
run 01_ddl_tablas.sql
run 02_ddl_restricciones.sql
salida="$($MYSQL --force < 05_pruebas_restricciones.sql 2>&1 || true)"
errores="$(grep '^ERROR' <<<"$salida" || true)"
echo "$errores"
total="$(grep -c . <<<"$errores" || true)"
# P1-P26 + 2 choques de horario (UNIQUE) deben ser rechazados; nada más.
esperados=28
inesperados="$(grep -Ev '^ERROR (1048|1062|1364|1451|1452|3819) ' <<<"$errores" || true)"
if [[ "$total" -ne "$esperados" || -n "$inesperados" ]]; then
  echo "::error::Se esperaban $esperados rechazos de restricciones y hubo $total"; echo "$inesperados"; exit 1
fi
echo "OK: las $esperados operaciones inválidas fueron rechazadas por la base"

echo "== Parte 4: transacciones e índices =="
run 08_transacciones_concurrencia.sql
run 09_indices_explain.sql
echo "Todo OK"
