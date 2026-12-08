# CVTM – Base de datos del Centro Veterinario y Tienda de Mascotas

[![Pruebas SQL](https://github.com/bgonzalezc/bases-de-datos-cvtm/actions/workflows/pruebas.yml/badge.svg)](https://github.com/bgonzalezc/bases-de-datos-cvtm/actions/workflows/pruebas.yml)

Implementación en **MySQL 8.0** de la base de datos `veterinaria_db` para un centro veterinario con tienda de mascotas (CVTM). Proyecto del ramo **ICIF F004 Bases de Datos**, Facultad de Ingeniería, Universidad San Sebastián, Bellavista, Chile.

Este repositorio corresponde a la **versión final del proyecto (Solemne 3)**: los scripts y la documentación siguen la Solemne 1 corregida y la Solemne 2 corregida, compiladas en el compendio de la Solemne 3.

## Integrantes

- Bastian Aguilar Araya
- Nicolás Cifuentes Westhoff
- Benjamín González
- Neil Osorio Morán
- Eydan Seguel Pérez

## Qué incluye

- **14 tablas**: Cliente, Veterinario, Cajero, Proveedor, Mascota, Historial_Responsable, Prestacion, Producto, Cita, Ficha_Medica, Venta, Inventario, Detalle_Venta y Detalle_Prestacion.
- **Restricciones**: 14 PRIMARY KEY, 16 FOREIGN KEY (`ON UPDATE CASCADE` y `ON DELETE RESTRICT` / `SET NULL`), 15 CHECK y 2 UNIQUE, más valores DEFAULT en `Cita.Estado` y `Producto.Stock`.
- **Datos de prueba**: 3 filas por tabla (42 en total).
- **Pruebas**: P1 a P26 de restricciones, transacciones (F.1 y F.2), concurrencia y MVCC (H.1 y H.2), índices con EXPLAIN (I.1 a I.3) y privilegios (SEG1 a SEG8).
- **SQL avanzado**: CTE, CTE recursivas, 3 vistas, una vista materializada emulada con refresco diario y funciones de ventana.
- **Seguridad**: 7 roles con mínimo privilegio y usuarios con clave que expira en el primer inicio de sesión.

## Modelo de datos

![Modelo físico de veterinaria_db en notación Crow's Foot](docs/figuras/fig_crowsfoot.png)

*Modelo físico (notación Crow's Foot) con las 14 tablas, sus llaves y cardinalidades. Los diagramas de casos de uso, de clases y entidad-relación están en [`docs/figuras/`](docs/figuras/).*

## Estructura del repositorio

```text
.
├── README.md
├── run_all.sh
├── .github/workflows/pruebas.yml
├── ci/
│   └── verificar.sh
├── sql/
│   ├── 01_ddl_tablas.sql
│   ├── 02_ddl_restricciones.sql
│   ├── 03_datos_prueba.sql
│   ├── 04_consultas_verificacion.sql
│   ├── 05_pruebas_restricciones.sql
│   ├── 06_sql_avanzado.sql
│   ├── 07_seguridad.sql
│   ├── 08_transacciones_concurrencia.sql
│   ├── 09_indices_explain.sql
│   └── migraciones/
│       ├── V008__agregar_observacion_venta.sql
│       └── V008__revertir.sql
└── docs/
    ├── 01_introduccion_y_diagnostico.md
    ├── 02_requerimientos.md
    ├── 03_actores_procesos_reglas_datos.md
    ├── 04_modelo_conceptual.md
    ├── 05_modelo_logico_y_normalizacion.md
    ├── 06_algebra_relacional.md
    ├── 07_anexos.md
    ├── 08_modelo_fisico_y_diccionario.md
    ├── figuras/
    └── entregas/
        ├── Solemne1_Corregida_CVTM.docx
        ├── Solemne2_Corregida_CVTM.docx
        ├── Solemne3_Compendio_CVTM.docx
        └── Solemne3_Compendio_CVTM.pdf
```

## Scripts SQL

| Archivo | Contenido | Base sobre la que se ejecuta |
|---|---|---|
| `01_ddl_tablas.sql` | Parte A: crea `veterinaria_db` y las 14 tablas con sus llaves primarias. | Vacía |
| `02_ddl_restricciones.sql` | Parte B: llaves foráneas, UNIQUE, CHECK y DEFAULT. | Después de 01 |
| `03_datos_prueba.sql` | Lote base: 3 filas por tabla, en orden de dependencias. | Después de 02 |
| `04_consultas_verificacion.sql` | Verificación del servidor (`VERSION`, `DESCRIBE`), conteo de restricciones, 3 consultas de comprobación y los 10 reportes de gestión. | Con 03 |
| `05_pruebas_restricciones.sql` | Datos propios y pruebas P1 a P26 que deben fallar; DEFAULT, limitaciones L1 a L3 y acciones referenciales. | Recién creada con 01 y 02 |
| `06_sql_avanzado.sql` | CTE, CTE recursivas, vistas `v_agenda_clinica`, `v_venta_resumen` y `v_stock_critico`, vista materializada emulada (`veterinaria_dw.mv_ingresos_mensuales`), consultas OLTP/OLAP y funciones de ventana. | Con 03 |
| `07_seguridad.sql` | Roles, privilegios por tabla y por columna, usuarios y pruebas SEG1 a SEG8 (comentadas, se ejecutan con cada usuario). | Después de 06 |
| `08_transacciones_concurrencia.sql` | F.1 venta en una transacción con `SAVEPOINT` y `FOR UPDATE`; F.2 `ROLLBACK`; H.1 REPEATABLE READ y MVCC; H.2 READ COMMITTED (dos conexiones). | Con los datos de 05 |
| `09_indices_explain.sql` | EXPLAIN antes y después de crear `idx_producto_nombre`; índices compuesto y cubriente propuestos. | Con los datos de 05 |
| `migraciones/V008__*.sql` | Ejemplo de migración con su script inverso. | Cualquiera, con respaldo previo |

## Cómo ejecutar

### Requisitos

- MySQL 8.0 con el programador de eventos disponible (lo activa `06_sql_avanzado.sql`).
- MySQL Workbench o el cliente de consola `mysql`.

### Base completa (Linux o macOS)

```bash
./run_all.sh root
```

Ejecuta 01, 02, 03, 06 y 07. En Windows, abrir los mismos archivos en MySQL Workbench en ese orden.

### Paso a paso

| Paso | Archivo | Resultado esperado |
|---|---|---|
| 1 | `01_ddl_tablas.sql` | `SHOW TABLES;` muestra las 14 tablas. |
| 2 | `02_ddl_restricciones.sql` | 15 CHECK, 16 FOREIGN KEY, 14 PRIMARY KEY y 2 UNIQUE. |
| 3 | `03_datos_prueba.sql` | Cada tabla tiene 3 filas. |
| 4 | `04_consultas_verificacion.sql` | Cada reporte devuelve las filas mostradas en el informe. |
| 5 | `06_sql_avanzado.sql` | Vistas y vista materializada creadas. |
| 6 | `07_seguridad.sql` | Roles y usuarios creados. |

### Pruebas sobre una base recién creada

`05`, `08` y `09` usan sus propios datos, así que **no** se ejecutan sobre la base del paso 3:

1. `DROP DATABASE IF EXISTS veterinaria_db;`
2. Ejecutar `01_ddl_tablas.sql` y `02_ddl_restricciones.sql`.
3. Ejecutar `05_pruebas_restricciones.sql` **sentencia por sentencia** (el primer error detiene un script completo) o con `mysql --force`, que sigue después de cada error.
4. Ejecutar `08_transacciones_concurrencia.sql` (las pruebas H usan dos conexiones) y `09_indices_explain.sql`.

Códigos de error esperados: 1452 (llave foránea inexistente), 1451 (RESTRICT al borrar), 1062 (UNIQUE duplicado), 3819 (CHECK), 1048 y 1364 (NOT NULL), 1142 y 1143 (privilegio denegado sobre tabla o columna).

**Verificación (07/12/2026, MySQL 8.0.46):** los scripts 01 a 09 se ejecutaron en bases de prueba recién creadas. 01, 02, 03, 04, 06, 07 y 09 terminan sin errores. En 05, las 26 pruebas P1–P26, L4 y C1 (antes de cancelar) dan el error esperado; CASCADE y SET NULL propagan los cambios. En 08, F.1 deja el stock en 28, F.2 vuelve a 28 tras el ROLLBACK, H.1 (REPEATABLE READ) sigue leyendo 28 y H.2 (READ COMMITTED) lee 29.

### Integración continua

Cada push ejecuta [`ci/verificar.sh`](ci/verificar.sh) en GitHub Actions sobre un servidor MySQL 8.0 limpio:

1. Crea la base completa (01, 02, 03, 04, 06 y 07) y comprueba que existan los 7 roles y los 6 usuarios.
2. Aplica la migración V008 y la revierte.
3. Recrea la base y ejecuta 05: exige que las 28 operaciones inválidas (P1–P26 y los dos choques de horario) sean rechazadas, y solo con los códigos esperados.
4. Ejecuta 08 y 09.

Para correrlo en local: `MYSQL="mysql -uroot -p" ./ci/verificar.sh` (sobre un servidor sin la base ni los roles creados).

## Respaldos y recuperación

Política propuesta para el CVTM (Solemne 2, sección XIII.G); se ejecuta en la terminal, no en Workbench:

```bash
# Respaldo completo diario (02:30)
mysqldump -u usr_respaldo -p --single-transaction --routines --events --triggers \
          --databases veterinaria_db veterinaria_dw > cvtm_AAAA-MM-DD.sql

# Recuperación completa en un servidor nuevo o vacío
mysql -u root -p < cvtm_AAAA-MM-DD.sql

# Recuperación hasta un instante: restaurar el respaldo y reaplicar el binlog
mysqlbinlog --start-datetime="AAAA-MM-DD 02:30:00" --stop-datetime="AAAA-MM-DD HH:MM:SS" \
            binlog.000012 | mysql -u root -p
```

Pasos de una recuperación: detener la aplicación, restaurar el último respaldo completo, reaplicar el binlog hasta justo antes del error, verificar conteos y huérfanos, reactivar la aplicación y anotar el incidente en la bitácora.

## Documentación

- `docs/01` a `docs/07`: Solemne 1 corregida en Markdown (diagnóstico, requerimientos, actores, procesos y reglas, modelo conceptual con 14 casos de uso extendidos, modelo lógico y normalización hasta 3FN, álgebra relacional y anexos).
- `docs/08`: modelo físico y diccionario de datos (Solemne 2, sección VI).
- `docs/figuras/`: diagramas de casos de uso, clases UML, entidad-relación y Crow's Foot.
- `docs/entregas/`: Solemne 1 corregida, Solemne 2 corregida y el compendio de la Solemne 3 (Word y PDF, con índice).

## Limitaciones conocidas

- No se verifica automáticamente que `Subtotal = Cantidad × Precio`.
- `Producto.Stock` no se actualiza solo con los movimientos de `Inventario` (la transacción F.1 lo hace explícitamente).
- La base no exige que la ficha la firme el mismo veterinario que atendió la cita.

Estas reglas se aplican en la capa de lógica de negocio (Solemne 2, sección XIII.E).
