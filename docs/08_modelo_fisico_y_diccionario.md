> Fuente: Solemne 2 corregida, sección VI (Parte II del compendio de la Solemne 3).

## VI. Modelo Físico y Diccionario de Datos

*A. Modelo Físico y Diccionario de Datos*

En esta sección se presenta el modelo físico de la base de datos del Centro Veterinario y Tienda de Mascotas (CVTM). A continuación, se detalla, tabla por tabla, cada atributo con su tipo de dato en MySQL 8.0, su rol como clave primaria o foránea, si admite valores nulos y una breve descripción de su uso. Este diccionario sirve como guía para entender cómo se organiza la información antes de revisar el código.

- **Tabla Cliente**

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| Rut_Cliente | VARCHAR(12) | PK | NOT NULL | Identificador único del cliente (RUT) |
| Nombre | VARCHAR(100) | Atributo | NOT NULL | Nombre completo del cliente |
| Correo_Electronico | VARCHAR(100) | Atributo | NULL | Correo electrónico de contacto |
| Telefono | VARCHAR(15) | Atributo | NULL | Teléfono de contacto |

Tabla Veterinario

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| Rut_Veterinario | VARCHAR(12) | PK | NOT NULL | Identificador único del médico veterinario |
| Nombre | VARCHAR(100) | Atributo | NOT NULL | Nombre del profesional |
| Especialidad | VARCHAR(60) | Atributo | NULL | Especialidad clínica |
| Telefono | VARCHAR(15) | Atributo | NULL | Teléfono de contacto del profesional |

- Tabla Cajero

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| Rut_Cajero | VARCHAR(12) | PK | NOT NULL | Identificador único del cajero |
| Nombre | VARCHAR(100) | Atributo | NOT NULL | Nombre completo del cajero |
| Turno | VARCHAR(20) | Atributo | NULL | Turno laboral asignado |

- Tabla Proveedor

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| Rut_Proveedor | VARCHAR(12) | PK | NOT NULL | Identificador del proveedor |
| Nombre_Proveedor | VARCHAR(100) | Atributo | NOT NULL | Razón social o nombre comercial |
| Telefono | VARCHAR(15) | Atributo | NULL | Teléfono comercial |
| Correo_Electronico | VARCHAR(100) | Atributo | NULL | Correo de contacto comercial |
| Direccion | VARCHAR(150) | Atributo | NULL | Dirección de la distribuidora |

- Tabla Mascota

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Mascota | INT | PK | NOT NULL | Identificador autoincremental de la mascota |
| Nombre | VARCHAR(50) | Atributo | NOT NULL | Nombre de la mascota |
| Especie | VARCHAR(30) | Atributo | NULL | Especie (Canino, Felino, etc.) |
| Raza | VARCHAR(50) | Atributo | NULL | Raza de la mascota |
| Fecha_Nacimiento | DATE | Atributo | NULL | Fecha estimada de nacimiento |
| Sexo | CHAR(1) | Atributo | NULL | Sexo ('M' o 'H') |
| Rut_Cliente | VARCHAR(12) | FK base | NOT NULL | RUT del dueño (referencia a Cliente) |

- Tabla Prestacion

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Prestacion | INT | PK | NOT NULL | Identificador autoincremental del servicio |
| Nombre_Prestacion | VARCHAR(100) | Atributo | NOT NULL | Nombre del procedimiento médico |
| Descripcion | VARCHAR(255) | Atributo | NULL | Descripción de la atención clínica |
| Precio | DECIMAL(10,2) | Atributo | NOT NULL | Arancel asignado al servicio |
| Duracion_Min | INT | Atributo | NULL | Duración estimada en minutos |

- Tabla Producto

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Producto | INT | PK | NOT NULL | Identificador autoincremental del producto |
| Nombre_Producto | VARCHAR(100) | Atributo | NOT NULL | Nombre del producto comercial |
| Precio_Unitario | DECIMAL(10,2) | Atributo | NOT NULL | Precio de venta |
| Stock | INT | Atributo | NOT NULL | Cantidad disponible en tienda |
| Fecha_Vencimiento | DATE | Atributo | NULL | Fecha de expiración del lote |
| Rut_Proveedor | VARCHAR(12) | FK base | NULL | Proveedor que suministra el producto |

- Tabla Cita

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| N_Cita | INT | PK | NOT NULL | Identificador único de la cita médica |
| Fecha_Hora | DATETIME | Atributo | NOT NULL | Fecha y hora reservada |
| Estado | VARCHAR(20) | Atributo | NOT NULL | Estado (pendiente, confirmada, atendida) |
| ID_Mascota | INT | FK base | NOT NULL | Mascota citada (referencia a Mascota) |
| Rut_Veterinario | VARCHAR(12) | FK base | NOT NULL | Veterinario a cargo (referencia a Veterinario) |
| Bloque_Activo | DATETIME | Columna Generada | NULL | Igual a Fecha_Hora si la cita esta activa, NULL si está cancelada o ausente |

- Tabla Venta

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Venta | INT | PK | NOT NULL | Identificador autoincremental de la venta |
| Fecha_Pago | DATE | Atributo | NOT NULL | Fecha de realización del pago |
| Monto_Venta | DECIMAL(10,2) | Atributo | NOT NULL | Monto total cancelado |
| Forma_Pago | VARCHAR(20) | Atributo | NULL | Medio de pago utilizado |
| Rut_Cliente | VARCHAR(12) | FK base | NULL | Cliente que compra (referencia a Cliente) |
| Rut_Cajero | VARCHAR(12) | FK base | NOT NULL | Cajero emisor (referencia a Cajero) |

- Tabla Ficha_Medica

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Ficha | INT | PK | NOT NULL | Identificador autoincremental de la ficha |
| Diagnostico | VARCHAR(255) | Atributo | NOT NULL | Diagnóstico emitido |
| Tratamiento | VARCHAR(255) | Atributo | NULL | Prescripción o tratamiento indicado |
| Observaciones | VARCHAR(255) | Atributo | NULL | Notas complementarias de seguimiento |
| Fecha_Registro | DATE | Atributo | NOT NULL | Fecha de confección de la ficha |
| N_Cita | INT | FK base | NOT NULL | Cita originaria (relación 1:0..1) |
| Rut_Veterinario | VARCHAR(12) | FK base | NOT NULL | Médico que firma el registro clínico |

- Tabla Inventario

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Movimiento | INT | PK | NOT NULL | Identificador autoincremental del movimiento |
| ID_Producto | INT | FK base | NOT NULL | Producto afectado (referencia a Producto) |
| Tipo_Movimiento | VARCHAR(20) | Atributo | NOT NULL | Operación ('entrada' o 'salida') |
| Cantidad | INT | Atributo | NOT NULL | Unidades involucradas |
| Fecha_Movimiento | DATETIME | Atributo | NOT NULL | Timestamp de la operación |
| Rut_Proveedor | VARCHAR(12) | FK base | NULL | Proveedor abastecedor (si es entrada) |

- Tabla Detalle_Venta

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Venta | INT | PK Compuesta | NOT NULL | Venta asociada (referencia a Venta) |
| ID_Producto | INT | PK Compuesta | NOT NULL | Producto vendido (referencia a Producto) |
| Cantidad | INT | Atributo | NOT NULL | Cantidad de unidades adquiridas |
| Subtotal | DECIMAL(10,2) | Atributo | NOT NULL | Cantidad x Precio unitario |

- Tabla Detalle_Prestacion

| Atributo | Tipo de Dato (MySQL 8.0) | Clave / Rol | Nulidad | Descripción / Dominio |
|---|---|---|---|---|
| ID_Venta | INT | PK Compuesta | NOT NULL | Venta asociada (referencia a Venta) |
| ID_Prestacion | INT | PK Compuesta | NOT NULL | Servicio cobrado (referencia a Prestacion) |
| Cantidad | INT | Atributo | NOT NULL | Cantidad de prestaciones |
| Precio_Aplicado | DECIMAL(10,2) | Atributo | NOT NULL | Arancel efectivo cobrado |
| Subtotal | DECIMAL(10,2) | Atributo | NOT NULL | Cantidad x Precio aplicado |

**14. Tabla Historial_Responsable**

| **Atributo** | **Tipo de Dato (MySQL 8.0)** | **Clave / Rol** | **Nulidad** | **Descripción / Dominio** |
|---|---|---|---|---|
| ID_Historial | INT | PK | NOT NULL | Identificador autoincremental del registro |
| ID_Mascota | INT | FK base | NOT NULL | Mascota asociada (referencia a Mascota) |
| Rut_Cliente | VARCHAR(12) | FK base | NOT NULL | Cliente responsable en ese período (referencia a Cliente) |
| Fecha_Inicio | DATE | Atributo | NOT NULL | Fecha desde la que es responsable |
| Fecha_Fin | DATE | Atributo | NULL | Fecha de término; NULL si es el responsable actual (≥ Fecha_Inicio) |

*B. Normalización (3FN)*

**1. Criterios aplicados**

**1FN:** todas las tablas tienen clave primaria y atributos atómicos (un valor por celda, sin grupos repetidos).

**2FN:** cumple 1FN y ningún atributo no clave depende solo de una parte de una clave compuesta. Solo importa en las tablas con PK compuesta: Detalle_Venta y Detalle_Prestacion.

**3FN:** cumple 2FN y no existen dependencias transitivas: todo atributo no clave depende directamente de la clave, “la clave, toda la clave y nada más que la clave”.

**BCNF:** para cada dependencia funcional X → Y no trivial, X es superclave.

**2. Dependencias funcionales por tabla**

| **Tabla** | **Clave primaria** | **Claves candidatas adicionales** | **Dependencias funcionales** | **Forma normal** |
|---|---|---|---|---|
| Cliente | Rut_Cliente | — | Rut_Cliente → Nombre, Correo_Electronico, Telefono | BCNF |
| Veterinario | Rut_Veterinario | — | Rut_Veterinario → Nombre, Especialidad, Telefono | BCNF |
| Cajero | Rut_Cajero | — | Rut_Cajero → Nombre, Turno | BCNF |
| Proveedor | Rut_Proveedor | — | Rut_Proveedor → Nombre_Proveedor, Telefono, Correo_Electronico, Direccion | BCNF |
| Mascota | ID_Mascota | — | ID_Mascota → Nombre, Especie, Raza, Fecha_Nacimiento, Sexo, Rut_Cliente | BCNF |
| Historial_Responsable | ID_Historial | — | ID_Historial → ID_Mascota, Rut_Cliente, Fecha_Inicio, Fecha_Fin | BCNF |
| Prestacion | ID_Prestacion | — | ID_Prestacion → Nombre_Prestacion, Descripcion, Precio, Duracion_Min | BCNF |
| Producto | ID_Producto | — | ID_Producto → Nombre_Producto, Precio_Unitario, Stock, Fecha_Vencimiento, Rut_Proveedor | BCNF |
| Cita | N_Cita | — | N_Cita → Fecha_Hora, Estado, ID_Mascota, Rut_Veterinario, Bloque_Activo; además (Estado, Fecha_Hora) → Bloque_Activo | 3FN (ver 3.3) |
| Venta | ID_Venta | — | ID_Venta → Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, Rut_Cajero | BCNF |
| Ficha_Medica | ID_Ficha | N_Cita (UNIQUE) | ID_Ficha → Diagnostico, Tratamiento, Observaciones, Fecha_Registro, N_Cita, Rut_Veterinario; N_Cita → ID_Ficha y demás atributos | BCNF |
| Inventario | ID_Movimiento | — | ID_Movimiento → ID_Producto, Tipo_Movimiento, Cantidad, Fecha_Movimiento, Rut_Proveedor | BCNF |
| Detalle_Venta | (ID_Venta, ID_Producto) | — | (ID_Venta, ID_Producto) → Cantidad, Subtotal | BCNF |
| Detalle_Prestacion | (ID_Venta, ID_Prestacion) | — | (ID_Venta, ID_Prestacion) → Cantidad, Precio_Aplicado, Subtotal | BCNF |

**3. Análisis de casos relevantes**

**3.1 Tablas con clave compuesta (2FN).** En Detalle_Venta, Cantidad y Subtotal describen la línea de la venta de un producto específico, por lo que dependen de la clave completa (ID_Venta, ID_Producto) y no de ID_Venta o ID_Producto por separado. Lo mismo ocurre en Detalle_Prestacion con Cantidad, Precio_Aplicado y Subtotal. El nombre y el precio del producto o de la prestación no se repiten en estas tablas: viven en Producto y Prestacion y se enlazan por clave foránea, lo que evita dependencias parciales.

**3.2 Eliminación de dependencias transitivas.** Los datos descriptivos de otras entidades se guardan una sola vez y se referencian por FK:

Los datos del dueño (nombre, teléfono, correo) están en Cliente, no en Mascota ni Venta.

Los datos del veterinario están en Veterinario, no en Cita ni Ficha_Medica.

Los datos del proveedor están en Proveedor, no en Producto ni Inventario.

Los datos de la mascota están en Mascota, no en Cita.

Así, un cambio de teléfono o de nombre se hace en un solo lugar, sin anomalías de actualización, inserción ni borrado.

**3.3 Columna derivada Bloque_Activo en Cita.** Es una columna generada (STORED) que vale Fecha_Hora si la cita está activa y NULL si está cancelada o ausente. Depende funcionalmente de (Estado, Fecha_Hora), que no son superclave, por lo que introduce una dependencia transitiva (N_Cita → Estado, Fecha_Hora → Bloque_Activo). En sentido estricto, la tabla física Cita no cumple 3FN. En el diseño lógico Cita sí cumple 3FN, porque Bloque_Activo no forma parte de él: es un recurso físico que calcula el motor y que se acepta a propósito porque:

Es **calculada por el motor**: no se inserta ni se actualiza a mano, por lo que no puede quedar inconsistente.

Es el mecanismo que permite aplicar la regla de negocio “un veterinario no puede tener dos citas en el mismo bloque horario” mediante UNIQUE (Rut_Veterinario, Bloque_Activo), liberando el bloque cuando la cita se cancela.

**3.4 Excepciones deliberadas: valores históricos.** Tres atributos podrían calcularse a partir de otros, pero se almacenan para conservar el valor real de cada transacción:

Detalle_Venta.Subtotal y Detalle_Prestacion.Subtotal (cantidad × precio).

Detalle_Prestacion.Precio_Aplicado: arancel efectivo cobrado, que puede diferir del precio vigente de Prestacion.Precio.

Venta.Monto_Venta: total de la venta. Podría calcularse desde sus propios detalles, que ya guardan el subtotal cobrado; se guarda para el cierre de caja y, como es un dato repetido, la consulta Q1 de reconciliación (sección XII) verifica que coincida con la suma de Detalle_Venta y Detalle_Prestacion.

Si el precio de un producto o prestación cambia en el futuro, las ventas pasadas deben seguir mostrando lo que realmente se cobró. Calcularlo en cada consulta alteraría el historial contable. Por eso no es redundancia accidental, sino un registro histórico. El DDL no verifica que Subtotal = Cantidad × Precio, lo que se declara como limitación L1.

**3.5 Responsable actual y Historial_Responsable.** Mascota.Rut_Cliente guarda el responsable **actual** y Historial_Responsable guarda los responsables **anteriores y el actual** con su período (Fecha_Inicio, Fecha_Fin). El responsable actual aparece, por tanto, en ambas tablas (el registro del historial con Fecha_Fin IS NULL). Se mantiene así por una razón práctica: el responsable actual se consulta en casi toda operación (citas, ventas, contacto) y resolverlo con una búsqueda en el historial agregaría un JOIN y un filtro a cada consulta. Cada una de las dos tablas cumple 3FN por separado; la redundancia entre ambas se controla desde la capa de lógica de negocio, que debe actualizar las dos al cambiar de dueño (cierra el registro anterior con Fecha_Fin, abre uno nuevo y actualiza Mascota.Rut_Cliente).

**Justificación de Normalización (hasta 3FN):** El esquema relacional actualizado cumple con los principios de normalización:

**1FN:** Todas las 14 entidades poseen una clave primaria única (ej. ID_Historial) y atributos atómicos sin grupos repetitivos.

**2FN:** Las tablas con claves primarias simples no presentan dependencias funcionales parciales. Todos los atributos dependen por completo de su PK.

**3FN:** Se eliminaron las dependencias transitivas. En la tabla Historial_Responsable, los atributos Fecha_Inicio y Fecha_Fin dependen directa y exclusivamente de ID_Historial, y no de las llaves foráneas de mascota o cliente.

**3.6 Relación 1:0..1 entre Cita y Ficha_Medica.** Ficha_Medica tiene clave primaria propia (ID_Ficha) y una segunda clave candidata N_Cita, protegida con UNIQUE. Como ambas determinan al resto de atributos y ambas son superclaves, la tabla cumple BCNF.

**4. Tipos de llaves del modelo**

| **Tipo** | **Definición** | **Ejemplos en el modelo** |
|---|---|---|
| Llave primaria | Identifica de forma única cada fila | Rut_Cliente, ID_Mascota, N_Cita, (ID_Venta, ID_Producto) |
| Llave candidata / secundaria única | Otra columna que también identifica una fila (UNIQUE) | Ficha_Medica.N_Cita; (Rut_Veterinario, Bloque_Activo) en Cita |
| Llave foránea | Referencia a la PK de otra tabla | Mascota.Rut_Cliente → Cliente; Cita.ID_Mascota → Mascota; Historial_Responsable.ID_Mascota → Mascota |

**5. Conclusión de la normalización**

En el diseño lógico, las 14 tablas cumplen 1FN, 2FN y 3FN. En el modelo físico, Cita incorpora la columna generada Bloque_Activo, que crea una dependencia transitiva aceptada a propósito y controlada por el motor; las otras trece tablas cumplen además BCNF. Las únicas redundancias existentes (valores históricos de transacciones y responsable actual) son deliberadas y están documentadas.
