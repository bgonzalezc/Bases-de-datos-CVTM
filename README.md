# CVTM – Base de datos del Centro Veterinario y Tienda de Mascotas

Implementación en **MySQL 8.0** de la base de datos `veterinaria_db` para un centro veterinario con tienda de mascotas (CVTM). Proyecto del ramo **ICIF F004 Bases de Datos**, Facultad de Ingeniería, Universidad San Sebastián, Bellavista, Chile.

## Integrantes

- Bastian Aguilar Araya
- Nicolas Cifuentes Westhoff
- Benjamín González
- Neil Osorio Morán
- Eydan Seguel Perez

## Qué incluye

- **14 tablas** para clientes, mascotas, historial de responsables, veterinarios, cajeros, citas, fichas médicas, prestaciones, productos, proveedores, inventario y ventas.
- **16 claves foráneas** con `ON UPDATE CASCADE` y `ON DELETE RESTRICT` / `SET NULL`, según corresponda.
- Restricciones **CHECK**, **UNIQUE** y valores **DEFAULT** (`Cita.Estado`, `Producto.Stock`).
- Datos de prueba: **3 registros por tabla (42 en total)**.
- **26 pruebas de restricciones** (P1 a P26), consultas de gestión, CTE, vistas, funciones de ventana, transacciones, índices, seguridad y respaldos.
- Documentación del modelo (negocio, requerimientos, modelo conceptual y lógico, 3FN, álgebra relacional, diccionario de datos) y las entregas en Word (Solemnes 1, 2 y 3).

## Estructura del repositorio

```text
.
├── README.md
├── run_all.sh
├── sql/
│   ├── 01_crear_tablas.sql
│   ├── 02_restricciones.sql
│   ├── 03_datos_prueba.sql
│   ├── 04_consultas_verificacion.sql
│   ├── 05_pruebas_restricciones.sql
│   ├── 06_consultas_gestion.sql
│   ├── 07_cte_vistas.sql
│   ├── 08_funciones_ventana.sql
│   ├── 09_transacciones.sql
│   ├── 10_indices_explain.sql
│   ├── 11_seguridad.sql
│   └── 12_respaldos.sql
└── docs/
    ├── 01_descripción_negocio.md
    ├── 02_reglas_negocio.md
    ├── 03_requerimientos.md
    ├── 04_modelo_conceptual/
    │   ├── diagrama_casos_uso.md
    │   └── diagrama_clases.md
    ├── 05_modelo_logico/
    │   ├── modelo_entidad_relacion.md
    │   └── normalizacion_3fn.md
    ├── 06_algebra_relacional.md
    ├── 14_integracion_supertienda.md
    ├── diccionario_datos.md
    ├── figuras/
    │   ├── fig_casos_uso.png
    │   ├── fig_clases.png
    │   ├── fig_er.png
    │   └── fig_crowsfoot.png
    └── entregas/
        ├── Solemne1_Corregida_CVTM.docx
        ├── Solemne2_Corregida_CVTM.docx
        ├── Solemne3_Compendio_CVTM.docx
        └── Solemne3_Compendio_CVTM.pdf
```

## Scripts SQL

| Archivo | Contenido | Requiere |
|---|---|---|
| `01_crear_tablas.sql` | Crea la base `veterinaria_db`, las 14 tablas y sus claves primarias. | — |
| `02_restricciones.sql` | Claves foráneas, UNIQUE, CHECK y valores DEFAULT. | 01 |
| `03_datos_prueba.sql` | 3 registros por tabla (42 en total). | 01, 02 |
| `04_consultas_verificacion.sql` | Consultas JOIN para comprobar las relaciones entre tablas. | 03 |
| `05_pruebas_restricciones.sql` | Datos propios y 26 pruebas (P1 a P26) que deben fallar, más pruebas de DEFAULT, limitaciones y acciones referenciales. | 01, 02 sobre una base recién creada |
| `06_consultas_gestion.sql` | Consultas de gestión asociadas a los casos de uso (citas, fichas, stock, ventas, ingresos). | 03 |
| `07_cte_vistas.sql` | CTE (simples, múltiples y recursiva) y vistas de citas, ventas, fichas, inventario e historial de responsables; vista materializada emulada. | 03 |
| `08_funciones_ventana.sql` | `ROW_NUMBER`, `RANK`, `PARTITION BY`, acumulados y consultas analíticas. | 03 |
| `09_transacciones.sql` | Propiedades ACID, `SAVEPOINT`, manejo de errores, niveles de aislamiento, MVCC, bloqueos y XA. | 03 |
| `10_indices_explain.sql` | Crea (o recrea si ya existe) el índice compuesto `idx_cita_veterinario_fecha` sobre `Cita (Rut_Veterinario, Fecha_Hora)`. El análisis con `EXPLAIN` antes y después está en la Solemne 2, sección X.I. | 01 |
| `11_seguridad.sql` | Usuarios, roles, privilegios de mínimo privilegio, pruebas de acceso, contraseñas, auditoría y revocación. | 01, 02 |
| `12_respaldos.sql` | Políticas de respaldo, binary logs, recuperación (incluida PITR), migraciones y pruebas de recuperación. Los comandos de terminal (`mysqldump`, `mysql`) están como comentarios. | 01, 02 |

> `11_seguridad.sql` crea usuarios con contraseñas de ejemplo. Cámbialas antes de usar el script fuera de un entorno de pruebas.

## Cómo ejecutar el proyecto

### Requisitos

- MySQL 8.0.
- MySQL Workbench o el cliente de consola `mysql`.
- Git (opcional, para clonar el repositorio).

```bash
git clone https://github.com/bgonzalezc/Bases-de-datos-CVTM.git
cd Bases-de-datos-CVTM
```

### Ejecución automática (Linux o macOS)

```bash
./run_all.sh root
```

`run_all.sh` ejecuta 01, 02 y 03 en orden y pide la contraseña por consola. No ejecuta los demás scripts.

### Ejecución manual

| Paso | Archivo | Resultado esperado |
|---|---|---|
| 1 | `sql/01_crear_tablas.sql` | Base y 14 tablas creadas. |
| 2 | `sql/02_restricciones.sql` | Claves foráneas y restricciones creadas. |
| 3 | `sql/03_datos_prueba.sql` | 42 registros de prueba. |
| 4 | `sql/04_consultas_verificacion.sql` | Relaciones visibles mediante JOIN. |
| 5 | `sql/06` a `sql/12` | Consultas, SQL avanzado, transacciones, índices, seguridad y respaldos. |

Para comprobar las restricciones registradas:

```sql
SELECT CONSTRAINT_TYPE, COUNT(*)
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'veterinaria_db'
GROUP BY CONSTRAINT_TYPE;
```

### Pruebas de restricciones (P1 a P26)

`sql/05_pruebas_restricciones.sql` usa sus propios datos, así que **no** debe ejecutarse sobre la base que ya tiene los registros del paso 3:

1. `DROP DATABASE IF EXISTS veterinaria_db;`
2. Ejecutar `01_crear_tablas.sql` y `02_restricciones.sql`.
3. Ejecutar `05_pruebas_restricciones.sql` **sentencia por sentencia** (el primer error detiene un script completo).

Códigos de error esperados:

- 1452: clave foránea inexistente al insertar (incluye P24 y P25 sobre `Historial_Responsable`).
- 1451: `RESTRICT` al eliminar.
- 1062: valor `UNIQUE` duplicado.
- 3819: restricción `CHECK` (incluye P26, fechas de `Historial_Responsable`).
- 1048 y 1364: valores `NOT NULL`.

### Reiniciar la base

```sql
DROP DATABASE IF EXISTS veterinaria_db;
```

Después, volver a ejecutar desde el paso 1.

## Documentación

- `docs/`: descripción del negocio, reglas, requerimientos, modelo conceptual y lógico, normalización hasta 3FN, álgebra relacional, integración con SuperTienda y diccionario de datos.
- `docs/figuras/`: diagramas de casos de uso, clases UML, entidad-relación y Crow's Foot.
- `docs/entregas/`:
  - `Solemne1_Corregida_CVTM.docx`: Solemne 1 corregida (Entregas 1 a 4).
  - `Solemne2_Corregida_CVTM.docx`: Solemne 2 con las correcciones del profesor (Entregas 1 a 6).
  - `Solemne3_Compendio_CVTM.docx` y `.pdf`: compendio final con las Entregas 1 a 6 y las Solemnes 1 y 2, con índice.

Los umbrales de alerta de inventario son los mismos en todo el proyecto: stock de **20 unidades o menos** y vencimiento dentro de **60 días**.

## Limitaciones conocidas del modelo

- No se verifica automáticamente que `Subtotal = Cantidad × Precio`.
- `Producto.Stock` no se actualiza automáticamente con los movimientos de `Inventario`.
- La ficha médica no exige que la firme el mismo veterinario que atendió la cita.
- La validación de choque de horario solo detecta citas que empiezan a la misma hora; no considera la duración.
- La restricción `UNIQUE` de `N_Cita` permite como máximo una ficha por cita, pero no obliga a que toda cita tenga ficha.

Estas funciones podrían implementarse con triggers o restricciones adicionales.
