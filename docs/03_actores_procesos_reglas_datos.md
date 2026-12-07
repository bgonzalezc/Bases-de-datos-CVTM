> Fuente: Solemne 1 corregida (Parte I del compendio de la Solemne 3).

## IV. Actores, procesos, reglas, datos y arquitectura

### A. Actores y roles

Cada actor tiene un único nombre que se usa igual en los procesos, los casos de uso, la matriz de acceso y los roles del SGBD. En la versión anterior coexistían «Vendedor», «Vendedor/Cajero» y «Recepcionista» para cobrar ventas; ahora el actor que registra ventas y pagos es el **Cajero**, que coincide con la tabla Cajero y con la llave foránea Venta.Rut_Cajero.

**TABLA 7.** ACTORES DEL SISTEMA, RESPONSABILIDADES Y ROLES

| **Actor** | **Responsabilidades en el negocio** | **Casos de uso** | **Rol en el SGBD** |
|---|---|---|---|
| Recepcionista | Registra clientes y mascotas, registra cambios de responsable, agenda, confirma, reagenda y cancela citas. | UC1, UC2, UC3, UC4 | rol_recepcionista |
| Cajero | Registra ventas de productos y prestaciones y recibe el pago. | UC9, UC10 | rol_cajero (ver nota) |
| Veterinario | Atiende la cita, registra la ficha médica (diagnóstico, tratamiento, vacunación o procedimiento), la firma y consulta el historial clínico. | UC5, UC6, UC7, UC8 | rol_veterinario |
| Encargado de tienda | Registra entradas (abastecimiento de proveedores) y salidas de inventario, controla stock y vencimientos. | UC11, UC14 | rol_encargado_tienda |
| Administrador | Gestiona usuarios y permisos, actualiza precios y revisa reportes de ventas y rentabilidad. | UC12, UC13, UC14 | rol_administrador |
| Cliente | Solicita citas, consulta el historial de sus propias mascotas y compra en la tienda. | UC3, UC7, UC9 | Sin cuenta en la base; accede por la aplicación |
| Proveedor (externo) | Entrega productos a la tienda. No opera el sistema: sus entregas las registra el Encargado de tienda. | — | Sin cuenta en la base |
| Auxiliar veterinario (apoyo) | Prepara materiales para la atención consultando la mascota, la cita y la ficha. No registra datos ni inicia casos de uso propios; la hospitalización queda fuera del alcance. | — | rol_auxiliar_vet (solo lectura) |

*Nota de coherencia con la Solemne 2:* en el script de seguridad de la Solemne 2 los privilegios de venta se asignaron a rol_recepcionista porque el diagrama de casos de uso aún usaba «Vendedor/Cajero» (comentario C5062). Con el actor unificado, esos privilegios pasan a un rol rol_cajero; es el único ajuste que esta corrección propaga al nivel físico y queda registrado en la bitácora (Anexo B).

### B. Procesos del negocio

Cada proceso indica su actor, entradas, pasos, salida, los requerimientos que lo originan, los casos de uso que lo implementan y la consulta de álgebra relacional que demuestra que el modelo lo soporta (sección VII).

**TABLA 8.** PROCESOS DEL NEGOCIO Y SU TRAZABILIDAD

| **Proceso** | **Actor** | **Entrada** | **Pasos principales** | **Salida** | **RF** | **UC** | **Álgebra** |
|---|---|---|---|---|---|---|---|
| P1. Clientes y mascotas | Recepcionista | Datos del cliente y de la mascota | Registra al cliente; registra la mascota con su responsable; abre el período en Historial_Responsable; ante un cambio de dueño cierra el período vigente y abre uno nuevo. | Cliente y mascota registrados con responsable vigente e historial | RF-01, RF-02 | UC1, UC2 | Q2, Q3 |
| P2. Citas | Recepcionista | Mascota, veterinario, fecha y hora | Verifica disponibilidad; agenda en estado pendiente; confirma; cancela o marca ausente si corresponde. | Cita con estado; bloque horario ocupado o liberado | RF-03 | UC3, UC4 | Q4, Q5 |
| P3. Atención clínica | Veterinario | Cita del día e historial de la mascota | Abre la cita; consulta el historial; registra diagnóstico, tratamiento u otros; firma la ficha; marca la cita atendida. | Ficha médica firmada y cita atendida | RF-04, RF-05 | UC5–UC8 | Q1, Q6 |
| P4. Inventario y abastecimiento | Encargado de tienda | Producto, proveedor, cantidad y fecha | Registra entradas con proveedor y salidas; actualiza el stock; revisa stock bajo y vencimientos. | Inventario actualizado y alertas | RF-06, RF-08 | UC11 | Q7, Q8 |
| P5. Ventas y pagos | Cajero | Cliente (opcional), productos, prestaciones y forma de pago | Abre la venta; agrega líneas; calcula subtotales y monto; registra el pago; descuenta el stock; confirma la transacción. | Venta pagada, stock descontado | RF-07 | UC9, UC10 | Q9, Q10, Q13 |
| P6. Administración | Administrador | Precios, usuarios y período de reporte | Actualiza precios; crea usuarios y asigna roles; genera reportes de ventas y rentabilidad. | Precios vigentes, permisos y reportes | RF-09, RF-10 | UC12–UC14 | Q11, Q12 |

### C. Reglas de negocio

Cada regla indica el nivel donde se hace cumplir. Las reglas de integridad van en el **DDL** (llaves, CHECK, UNIQUE, columnas generadas). Las que dependen de la fecha actual, de conteos o de la identidad del usuario van en la **capa de lógica** de la aplicación o en los **roles del SGBD**.

**TABLA 9.** REGLAS DE NEGOCIO, NIVEL Y MECANISMO

| **ID** | **Regla** | **Nivel** | **Mecanismo** |
|---|---|---|---|
| RN-01 | Toda mascota está vinculada a un cliente responsable existente. | DDL | Mascota.Rut_Cliente NOT NULL + fk_mascota_cliente |
| RN-02 | Un cambio de responsable no sobrescribe la historia: se cierra el período vigente (Fecha_Fin) y se abre uno nuevo; luego se actualiza Mascota.Rut_Cliente. | DDL + lógica | Tabla Historial_Responsable (FK a Mascota y Cliente); los tres pasos en una sola transacción |
| RN-03 | Vigencia: cada mascota tiene exactamente un período vigente (Fecha_Fin NULL), su cliente es Mascota.Rut_Cliente y los períodos no se traslapan (el nuevo inicia el día en que termina el anterior o después). | DDL + lógica | chk_hist_fechas (Fecha_Fin ≥ Fecha_Inicio) en el DDL; unicidad del vigente y no traslape en la transacción de RN-02 con SELECT … FOR UPDATE |
| RN-04 | No existen dos clientes con el mismo RUT (igual para veterinarios, cajeros y proveedores). | DDL | PRIMARY KEY sobre el RUT |
| RN-05 | Un veterinario no puede tener dos citas activas en el mismo bloque. Las canceladas y ausentes no ocupan bloque. | DDL | Columna generada Bloque_Activo + uq_cita_vet_bloque (Rut_Veterinario, Bloque_Activo) |
| RN-06 | Un veterinario atiende como máximo 15 citas por día. | Lógica | Conteo de citas activas del día antes de insertar |
| RN-07 | No se agenda una cita en una fecha y hora pasadas. | Lógica | Comparación con la fecha del servidor al agendar |
| RN-08 | Una cita no se elimina: cambia de estado (pendiente, confirmada, atendida, cancelada, ausente). | DDL + roles | chk_cita_estado, DEFAULT 'pendiente'; ningún rol tiene DELETE sobre Cita |
| RN-09 | Cada ficha médica pertenece a una cita y cada cita tiene a lo más una ficha. | DDL | Ficha_Medica.N_Cita NOT NULL + fk_ficha_cita + uq_ficha_cita |
| RN-10 | El stock de un producto nunca es negativo. | DDL | chk_producto_stock (Stock ≥ 0), DEFAULT 0 |
| RN-11 | Se controla **un vencimiento por producto** (Producto.Fecha_Vencimiento), no por lote; un producto con 20 unidades o menos o que vence dentro de 60 días genera alerta. | DDL + consulta | Atributo Fecha_Vencimiento; vista v_stock_critico (S2) y consulta Q7 |
| RN-12 | Solo el Veterinario crea, edita y firma fichas; Recepcionista, Cajero, Encargado y Administrador no leen diagnósticos. | Roles | GRANT por rol según la matriz de la sección IV.H |
| RN-13 | Toda venta tiene un cajero y al menos una línea; su Monto_Venta es la suma de los subtotales de sus líneas; la venta, sus líneas y el descuento de stock se confirman juntos. | DDL + lógica | Rut_Cajero NOT NULL, chk_venta_monto; transacción de venta; conciliación Q10 |
| RN-14 | Un cambio de precio no altera las ventas pasadas. | Modelo | Detalle_Prestacion.Precio_Aplicado y los Subtotal guardan lo cobrado |
| RN-15 | Una entrada de inventario por abastecimiento registra su proveedor; una salida no lleva proveedor. | Lógica | Inventario.Rut_Proveedor opcional en el DDL y exigido para 'entrada' en la aplicación |
| RN-16 | Si se elimina un proveedor, sus productos y movimientos se conservan sin proveedor; solo el Administrador puede eliminar proveedores. | DDL + roles | ON DELETE SET NULL en fk_producto_proveedor y fk_inventario_proveedor; DELETE solo en rol_administrador |

La regla de la versión anterior que impedía eliminar un proveedor con órdenes de compra pendientes se retiró, porque la Solemne 2 eliminó los pedidos de compra del alcance; la reemplaza RN-16. También se retiró el control de vencimiento por lotes: el modelo guarda una sola fecha de vencimiento por producto (RN-11).

### D. Datos del negocio

Los datos se agrupan en cuatro ámbitos: personas (Cliente, Veterinario, Cajero, Proveedor), clínico (Mascota, Historial_Responsable, Cita, Ficha_Medica, Prestacion), tienda e inventario (Producto, Inventario) y ventas (Venta, Detalle_Venta, Detalle_Prestacion). La tabla indica dónde queda cada dato de negocio en el modelo final.

**TABLA 10.** DATOS DEL NEGOCIO Y SU UBICACIÓN EN EL MODELO

| **Ámbito** | **Dato de negocio** | **Tabla.Atributo** |
|---|---|---|
| Personas | RUT y nombre del responsable | Cliente.Rut_Cliente, Cliente.Nombre |
| Personas | Contacto del responsable | Cliente.Correo_Electronico, Cliente.Telefono |
| Personas | Veterinario y especialidad | Veterinario.Rut_Veterinario, Veterinario.Nombre, Veterinario.Especialidad, Veterinario.Telefono |
| Personas | Cajero y turno | Cajero.Rut_Cajero, Cajero.Nombre, Cajero.Turno |
| Personas | Proveedor y contacto | Proveedor.Rut_Proveedor, Proveedor.Nombre_Proveedor, Proveedor.Telefono, Proveedor.Correo_Electronico, Proveedor.Direccion |
| Clínico | Datos de la mascota | Mascota.Nombre, Mascota.Especie, Mascota.Raza, Mascota.Fecha_Nacimiento, Mascota.Sexo |
| Clínico | Responsable vigente | Mascota.Rut_Cliente |
| Clínico | Responsables anteriores y vigencia | Historial_Responsable.Rut_Cliente, Historial_Responsable.Fecha_Inicio, Historial_Responsable.Fecha_Fin |
| Clínico | Fecha, hora y estado de la cita | Cita.Fecha_Hora, Cita.Estado |
| Clínico | Veterinario que atiende la cita | Cita.Rut_Veterinario |
| Clínico | Bloque ocupado por la cita | Cita.Bloque_Activo (derivado) |
| Clínico | Diagnóstico, tratamiento y observaciones | Ficha_Medica.Diagnostico, Ficha_Medica.Tratamiento, Ficha_Medica.Observaciones, Ficha_Medica.Fecha_Registro |
| Clínico | Veterinario que firma la ficha | Ficha_Medica.Rut_Veterinario |
| Clínico / ventas | Prestación, arancel y duración | Prestacion.Nombre_Prestacion, Prestacion.Descripcion, Prestacion.Precio, Prestacion.Duracion_Min |
| Tienda | Producto, precio y vencimiento | Producto.Nombre_Producto, Producto.Precio_Unitario, Producto.Fecha_Vencimiento |
| Tienda | Existencias | Producto.Stock |
| Tienda | Entradas y salidas | Inventario.Tipo_Movimiento, Inventario.Cantidad, Inventario.Fecha_Movimiento, Inventario.Rut_Proveedor |
| Ventas | Fecha, monto y forma de pago | Venta.Fecha_Pago, Venta.Monto_Venta, Venta.Forma_Pago, Venta.Rut_Cajero |
| Ventas | Productos vendidos | Detalle_Venta.Cantidad, Detalle_Venta.Subtotal |
| Ventas | Prestaciones cobradas | Detalle_Prestacion.Cantidad, Detalle_Prestacion.Precio_Aplicado, Detalle_Prestacion.Subtotal |

### E. Consultas de información

Las consultas son las preguntas que el negocio necesita responder. Las diez primeras son las mismas de la Solemne 2; las dos últimas se agregan para respaldar el proceso P1 y el historial de responsables. Cada una se expresa en álgebra relacional en la sección VII.

**TABLA 11.** CONSULTAS DE INFORMACIÓN DEL NEGOCIO

| **N.º** | **Consulta** | **Solicitante** | **Frecuencia** | **Álgebra** |
|---|---|---|---|---|
| 1 | Consultar el historial clínico de una mascota, incluyendo consultas, diagnósticos, tratamientos, vacunaciones y procedimientos. | Veterinario | En cada atención | Q1 |
| 2 | Consultar las citas programadas para una fecha, indicando la mascota, el cliente y el veterinario asignado. | Recepcionista | Diaria | Q4 |
| 3 | Consultar la disponibilidad de un veterinario para una fecha y horario determinados. | Recepcionista | Al agendar o modificar una cita | Q5 |
| 4 | Consultar las prestaciones y atenciones médicas registradas en las fichas clínicas (por mascota o por veterinario firmante). | Veterinario o Recepcionista | En cada control o atención | Q1, Q6 |
| 5 | Consultar los precios de productos y prestaciones, junto con el stock disponible de productos. | Encargado de tienda o Cajero | Diaria | Q11, Q7 |
| 6 | Consultar los productos próximos a vencer para facilitar su control. | Encargado de tienda | Semanal | Q7 |
| 7 | Consultar las ventas de un período, incluyendo productos, cantidades y montos. | Administrador | Diaria o al cierre mensual | Q9, Q10 |
| 8 | Consultar las ventas asociadas a un cliente para revisar su historial de compras. | Cajero o Administrador | Cuando sea necesario | Q13 |
| 9 | Consultar el abastecimiento y las entradas de inventario por proveedor. | Encargado de tienda | Diaria o en cada recepción | Q8 |
| 10 | Generar reportes de ventas y rentabilidad para la gestión administrativa. | Administrador | Semanal y al cierre mensual | Q12 |
| 11 | Consultar un cliente y sus mascotas (agregada en esta corrección). | Recepcionista | Al registrar o atender | Q2 |
| 12 | Consultar el historial de responsables de una mascota (agregada en esta corrección, RN-02). | Recepcionista | Al cambiar de responsable | Q3 |

### F. Metadatos

Los metadatos describen cada atributo con el mismo nombre, tipo, nulidad y restricción que el DDL de la Solemne 2 (fuente de verdad). «UQ» indica una llave alternativa (UNIQUE) y «GENERATED STORED» una columna que calcula el motor. Las restricciones se identifican por el nombre con que aparecen en el DDL.

**TABLA 12.** METADATOS DE LAS 14 TABLAS (COINCIDEN CON EL DDL)

| **Tabla** | **Atributo** | **Tipo** | **Nulo** | **Llave** | **Default / generado** | **Restricción** |
|---|---|---|---|---|---|---|
| Cliente | Rut_Cliente | VARCHAR(12) | No | PK | — | Formato RUT con guion y dígito verificador |
| Cliente | Nombre | VARCHAR(100) | No | — | — | — |
| Cliente | Correo_Electronico | VARCHAR(100) | Sí | — | — | Formato de correo (capa de lógica) |
| Cliente | Telefono | VARCHAR(15) | Sí | — | — | — |
| Veterinario | Rut_Veterinario | VARCHAR(12) | No | PK | — | Formato RUT |
| Veterinario | Nombre | VARCHAR(100) | No | — | — | — |
| Veterinario | Especialidad | VARCHAR(60) | Sí | — | — | — |
| Veterinario | Telefono | VARCHAR(15) | Sí | — | — | — |
| Cajero | Rut_Cajero | VARCHAR(12) | No | PK | — | Formato RUT |
| Cajero | Nombre | VARCHAR(100) | No | — | — | — |
| Cajero | Turno | VARCHAR(20) | Sí | — | — | — |
| Proveedor | Rut_Proveedor | VARCHAR(12) | No | PK | — | Formato RUT |
| Proveedor | Nombre_Proveedor | VARCHAR(100) | No | — | — | — |
| Proveedor | Telefono | VARCHAR(15) | Sí | — | — | — |
| Proveedor | Correo_Electronico | VARCHAR(100) | Sí | — | — | Formato de correo (capa de lógica) |
| Proveedor | Direccion | VARCHAR(150) | Sí | — | — | — |
| Mascota | ID_Mascota | INT | No | PK | AUTO_INCREMENT | — |
| Mascota | Nombre | VARCHAR(50) | No | — | — | — |
| Mascota | Especie | VARCHAR(30) | Sí | — | — | — |
| Mascota | Raza | VARCHAR(50) | Sí | — | — | — |
| Mascota | Fecha_Nacimiento | DATE | Sí | — | — | — |
| Mascota | Sexo | CHAR(1) | Sí | — | — | chk_mascota_sexo: 'M' o 'H' |
| Mascota | Rut_Cliente | VARCHAR(12) | No | FK → Cliente | — | fk_mascota_cliente; responsable vigente |
| Historial_Responsable | ID_Historial | INT | No | PK | AUTO_INCREMENT | — |
| Historial_Responsable | ID_Mascota | INT | No | FK → Mascota | — | fk_hist_mascota |
| Historial_Responsable | Rut_Cliente | VARCHAR(12) | No | FK → Cliente | — | fk_hist_cliente |
| Historial_Responsable | Fecha_Inicio | DATE | No | — | — | — |
| Historial_Responsable | Fecha_Fin | DATE | Sí | — | — | chk_hist_fechas: NULL o ≥ Fecha_Inicio; NULL = período vigente |
| Prestacion | ID_Prestacion | INT | No | PK | AUTO_INCREMENT | — |
| Prestacion | Nombre_Prestacion | VARCHAR(100) | No | — | — | — |
| Prestacion | Descripcion | VARCHAR(255) | Sí | — | — | — |
| Prestacion | Precio | DECIMAL(10,2) | No | — | — | chk_prestacion_precio: ≥ 0 |
| Prestacion | Duracion_Min | INT | Sí | — | — | chk_prestacion_duracion: NULL o > 0 |
| Producto | ID_Producto | INT | No | PK | AUTO_INCREMENT | — |
| Producto | Nombre_Producto | VARCHAR(100) | No | — | — | — |
| Producto | Precio_Unitario | DECIMAL(10,2) | No | — | — | chk_producto_precio: ≥ 0 |
| Producto | Stock | INT | No | — | DEFAULT 0 | chk_producto_stock: ≥ 0 |
| Producto | Fecha_Vencimiento | DATE | Sí | — | — | Un vencimiento por producto (RN-11) |
| Producto | Rut_Proveedor | VARCHAR(12) | Sí | FK → Proveedor | — | fk_producto_proveedor; ON DELETE SET NULL |
| Cita | N_Cita | INT | No | PK | AUTO_INCREMENT | — |
| Cita | Fecha_Hora | DATETIME | No | — | — | No en el pasado al agendar (capa de lógica) |
| Cita | Estado | VARCHAR(20) | No | — | DEFAULT 'pendiente' | chk_cita_estado: pendiente, confirmada, atendida, cancelada, ausente |
| Cita | ID_Mascota | INT | No | FK → Mascota | — | fk_cita_mascota |
| Cita | Rut_Veterinario | VARCHAR(12) | No | FK → Veterinario | — | fk_cita_veterinario |
| Cita | Bloque_Activo | DATETIME | Sí | UQ (con Rut_Veterinario) | GENERATED STORED | IF(Estado IN ('cancelada','ausente'), NULL, Fecha_Hora); uq_cita_vet_bloque |
| Venta | ID_Venta | INT | No | PK | AUTO_INCREMENT | — |
| Venta | Fecha_Pago | DATE | No | — | — | — |
| Venta | Monto_Venta | DECIMAL(10,2) | No | — | — | chk_venta_monto: ≥ 0; = suma de los subtotales (RN-13) |
| Venta | Forma_Pago | VARCHAR(20) | Sí | — | — | — |
| Venta | Rut_Cliente | VARCHAR(12) | Sí | FK → Cliente | — | fk_venta_cliente; ON DELETE SET NULL (venta sin cliente) |
| Venta | Rut_Cajero | VARCHAR(12) | No | FK → Cajero | — | fk_venta_cajero |
| Ficha_Medica | ID_Ficha | INT | No | PK | AUTO_INCREMENT | — |
| Ficha_Medica | Diagnostico | VARCHAR(255) | No | — | — | — |
| Ficha_Medica | Tratamiento | VARCHAR(255) | Sí | — | — | — |
| Ficha_Medica | Observaciones | VARCHAR(255) | Sí | — | — | — |
| Ficha_Medica | Fecha_Registro | DATE | No | — | — | — |
| Ficha_Medica | N_Cita | INT | No | FK → Cita, UQ | — | fk_ficha_cita; uq_ficha_cita (una ficha por cita) |
| Ficha_Medica | Rut_Veterinario | VARCHAR(12) | No | FK → Veterinario | — | fk_ficha_veterinario; veterinario que firma |
| Inventario | ID_Movimiento | INT | No | PK | AUTO_INCREMENT | — |
| Inventario | ID_Producto | INT | No | FK → Producto | — | fk_inventario_producto |
| Inventario | Tipo_Movimiento | VARCHAR(20) | No | — | — | chk_inventario_tipo: 'entrada' o 'salida' |
| Inventario | Cantidad | INT | No | — | — | chk_inventario_cantidad: > 0 |
| Inventario | Fecha_Movimiento | DATETIME | No | — | — | — |
| Inventario | Rut_Proveedor | VARCHAR(12) | Sí | FK → Proveedor | — | fk_inventario_proveedor; ON DELETE SET NULL; obligatorio en entradas (capa de lógica) |
| Detalle_Venta | ID_Venta | INT | No | PK, FK → Venta | — | fk_detventa_venta |
| Detalle_Venta | ID_Producto | INT | No | PK, FK → Producto | — | fk_detventa_producto |
| Detalle_Venta | Cantidad | INT | No | — | — | chk_detventa_cantidad: > 0 |
| Detalle_Venta | Subtotal | DECIMAL(10,2) | No | — | — | chk_detventa_subtotal: ≥ 0; importe cobrado |
| Detalle_Prestacion | ID_Venta | INT | No | PK, FK → Venta | — | fk_detprest_venta |
| Detalle_Prestacion | ID_Prestacion | INT | No | PK, FK → Prestacion | — | fk_detprest_prestacion |
| Detalle_Prestacion | Cantidad | INT | No | — | — | chk_detprest_cantidad: > 0 |
| Detalle_Prestacion | Precio_Aplicado | DECIMAL(10,2) | No | — | — | chk_detprest_precio: ≥ 0; precio vigente al cobrar |
| Detalle_Prestacion | Subtotal | DECIMAL(10,2) | No | — | — | chk_detprest_subtotal: ≥ 0; = Cantidad × Precio_Aplicado (derivado) |

Dominios con ejemplos de valores válidos e inválidos del CVTM:

**TABLA 13.** DOMINIOS CON EJEMPLOS

| **Dominio** | **Atributos** | **Valor válido** | **Valor rechazado y motivo** |
|---|---|---|---|
| RUT | Rut_Cliente, Rut_Veterinario, Rut_Cajero, Rut_Proveedor | 15.420.311-8 | 15420311 (sin dígito verificador; capa de lógica) |
| Estado de cita | Cita.Estado | atendida | anulada (chk_cita_estado, error 3819) |
| Fecha y hora de cita | Cita.Fecha_Hora | 2026-10-10 10:00:00 | Una fecha anterior a hoy al agendar (RN-07) |
| Sexo | Mascota.Sexo | H | F (chk_mascota_sexo) |
| Dinero | Precio, Precio_Unitario, Monto_Venta, Subtotal | 32000.00 | −5000.00 (CHECK ≥ 0) |
| Cantidad | Detalle_Venta.Cantidad, Inventario.Cantidad | 1 | 0 (CHECK > 0) |
| Tipo de movimiento | Inventario.Tipo_Movimiento | entrada | devolucion (chk_inventario_tipo) |
| Vigencia | Historial_Responsable.Fecha_Fin | NULL (vigente) o 2026-12-01 | Fecha anterior a Fecha_Inicio (chk_hist_fechas) |

Acciones referenciales [7]: las 16 llaves foráneas usan ON UPDATE CASCADE. Usan ON DELETE SET NULL las tres referencias opcionales (Producto.Rut_Proveedor, Venta.Rut_Cliente e Inventario.Rut_Proveedor) y ON DELETE RESTRICT las trece restantes, para no perder historial clínico, ventas ni movimientos.

### G. Arquitectura

Se adopta una arquitectura de tres capas:

- **Presentación:** pantallas por rol (Recepción, Caja, Clínica, Tienda, Administración y portal del Cliente). Solo muestran lo que el rol puede ver.

- **Lógica de negocio:** aplica las reglas que no puede garantizar el DDL (RN-02/RN-03 en transacción, RN-06, RN-07, RN-13, RN-15), valida formatos de RUT y correo, y filtra los datos del Cliente para que vea solo sus mascotas.

- **Datos:** MySQL 8.0 con InnoDB. Garantiza llaves, CHECK, UNIQUE, transacciones ACID, control de concurrencia y privilegios por rol.

### H. Acceso a datos sensibles

La matriz indica qué puede hacer cada rol sobre cada tabla (S = SELECT, I = INSERT, U = UPDATE, D = DELETE, − = sin acceso; entre paréntesis, la columna a la que se limita el privilegio). Se basa en la matriz de la Solemne 2, con los privilegios de venta trasladados de Recepcionista a Cajero.

**TABLA 14.** MATRIZ DE ACCESO ACTOR × TABLA

| **Tabla** | **Veterinario** | **Recepcionista** | **Cajero** | **Encargado** | **Administrador** | **Auxiliar** |
|---|---|---|---|---|---|---|
| Cliente | S | S I U | S | − | S | − |
| Mascota | S | S I U | − | − | S | S |
| Historial_Responsable | S | S I U (Fecha_Fin) | − | − | S | − |
| Cita | S, U (Estado) | S I U | − | − | S | S |
| Ficha_Medica | S I U | − | − | − | − | S |
| Veterinario | S | S | − | − | S I U | − |
| Cajero | − | − | S | − | S I U | − |
| Prestacion | S | S | S | − | S I U | − |
| Producto | S | S | S, U (Stock) | S I U | S, U (Precio_Unitario) | − |
| Proveedor | − | − | − | S I U | S I U D | − |
| Inventario | − | − | I (salida) | S I | S | − |
| Venta | − | − | S I | − | S | − |
| Detalle_Venta | − | − | S I | − | S | − |
| Detalle_Prestacion | − | − | S I | − | S | − |

**TABLA 15.** QUIÉN LEE Y QUIÉN MODIFICA CADA DATO SENSIBLE

| **Dato sensible** | **Tabla.Atributo** | **Lee** | **Modifica** |
|---|---|---|---|
| Diagnóstico y tratamiento | Ficha_Medica.Diagnostico, Tratamiento, Observaciones | Veterinario; Auxiliar (lectura); Cliente solo de su mascota vía aplicación | Solo Veterinario |
| Contacto del cliente | Cliente.Correo_Electronico, Cliente.Telefono | Recepcionista, Cajero, Veterinario, Administrador | Solo Recepcionista |
| Responsable de la mascota | Mascota.Rut_Cliente, Historial_Responsable | Recepcionista, Veterinario, Administrador | Solo Recepcionista (sin borrar períodos) |
| Montos y forma de pago | Venta.Monto_Venta, Forma_Pago y subtotales | Cajero, Administrador | Solo Cajero al registrar (sin UPDATE ni DELETE) |
| Precios | Producto.Precio_Unitario, Prestacion.Precio | Todos los roles internos | Solo Administrador |
| Contacto de proveedores | Proveedor.Telefono, Correo_Electronico, Direccion | Encargado, Administrador | Encargado, Administrador |

Ningún rol tiene DELETE sobre tablas transaccionales (Cita, Venta, detalles, Ficha_Medica, Inventario, Historial_Responsable): los errores se corrigen con un nuevo registro o un cambio de estado, para conservar la trazabilidad.
