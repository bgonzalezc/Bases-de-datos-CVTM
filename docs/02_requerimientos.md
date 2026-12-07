> Fuente: Solemne 1 corregida (Parte I del compendio de la Solemne 3).

## III. Requerimientos

Los requerimientos funcionales describen lo que el sistema debe hacer y los no funcionales cómo debe hacerlo [3]. Se obtuvieron de los procesos del negocio (sección IV.B). Se usa la redacción final de la Solemne 2: RF-08 trata el abastecimiento mediante entradas de inventario, RF-09 los precios y RF-10 los usuarios y permisos; se eliminaron las promociones y los pedidos de compra porque no forman parte del modelo. Prioridad: A = imprescindible para operar, M = necesaria para gestionar.

### A. Requerimientos funcionales

**TABLA 5.** REQUERIMIENTOS FUNCIONALES CON CRITERIO DE ACEPTACIÓN

| **ID** | **Requerimiento** | **Prior.** | **Criterio de aceptación** | **Proceso** | **UC** | **Tablas** |
|---|---|---|---|---|---|---|
| RF-01 | Registrar y gestionar clientes. | A | Un cliente con RUT nuevo queda registrado; un RUT repetido o sin nombre se rechaza. | P1 | UC1 | Cliente |
| RF-02 | Registrar y gestionar mascotas asociadas a su responsable, conservando el historial de responsables. | A | Toda mascota tiene un responsable existente; al cambiar de dueño se cierra el período anterior y se abre uno nuevo sin borrar nada. | P1 | UC2 | Mascota, Historial_Responsable |
| RF-03 | Gestionar citas: agenda, disponibilidad, modificación, cancelación y asistencia. | A | No se aceptan dos citas activas del mismo veterinario en el mismo bloque; cancelar o marcar ausente libera el bloque. | P2 | UC3, UC4 | Cita |
| RF-04 | Registrar atenciones y mantener el historial clínico. | A | Cada cita atendida tiene a lo más una ficha; el historial de una mascota se obtiene en una consulta. | P3 | UC5, UC7, UC8 | Ficha_Medica, Cita |
| RF-05 | Registrar diagnósticos, tratamientos, vacunaciones y procedimientos. | A | Una ficha sin diagnóstico se rechaza; tratamiento y observaciones son opcionales. | P3 | UC6 | Ficha_Medica |
| RF-06 | Gestionar productos e inventario: entradas, salidas, stock y vencimientos. | A | Ninguna salida deja stock negativo; la consulta de alerta lista los productos con stock bajo o vencimiento cercano. | P4 | UC11 | Producto, Inventario |
| RF-07 | Registrar ventas de productos y prestaciones y su pago. | A | Una venta guarda sus líneas, su cajero y su pago en una sola transacción; su monto coincide con la suma de sus líneas. | P5 | UC9, UC10 | Venta, Detalle_Venta, Detalle_Prestacion |
| RF-08 | Gestionar proveedores y registrar el abastecimiento mediante entradas de inventario. | M | Toda entrada de abastecimiento queda asociada a un proveedor existente y se puede consultar por proveedor. | P4 | UC11 | Proveedor, Inventario |
| RF-09 | Administrar los precios de productos y prestaciones. | M | Un precio negativo se rechaza; un cambio de precio no altera las ventas pasadas. | P6 | UC13 | Producto, Prestacion |
| RF-10 | Gestionar usuarios y permisos según su rol. | A | Cada usuario tiene un rol; un rol sin función clínica no puede leer diagnósticos. | P6 | UC12, UC14 | Roles del SGBD |

### B. Requerimientos no funcionales

**TABLA 6.** REQUERIMIENTOS NO FUNCIONALES CON META MEDIBLE

| **ID** | **Requerimiento** | **Meta medible** | **Verificación** |
|---|---|---|---|
| RNF-01 | Integridad y consistencia de los datos. | 0 registros huérfanos, 0 duplicados y 0 stock negativo. | Restricciones PK, FK, UNIQUE y CHECK; pruebas de rechazo (1062, 1452, 3819). |
| RNF-02 | Control de acceso según el rol del usuario. | 100 % de los usuarios con un rol asignado; 0 privilegios fuera de la matriz de acceso. | Matriz de la sección IV.H y pruebas de privilegios (error 1142/1143). |
| RNF-03 | Información centralizada y disponible para usuarios autorizados. | Una sola base para clínica y tienda; disponibilidad ≥ 99 % en horario de atención. | Todas las consultas Q1–Q13 se ejecutan sobre la misma base. |
| RNF-04 | Crecimiento del volumen sin degradar el funcionamiento. | Historial clínico (Q1) en ≤ 2 s con 50.000 fichas y 10 usuarios simultáneos. | Índices sobre las FK y EXPLAIN antes y después. |
| RNF-05 | Confidencialidad de clientes, mascotas, historial clínico y operaciones. | Solo Veterinario (y Auxiliar en lectura) accede a Ficha_Medica; integración sin datos personales ni clínicos. | Roles del SGBD y vistas de integración (Anexo A). |
