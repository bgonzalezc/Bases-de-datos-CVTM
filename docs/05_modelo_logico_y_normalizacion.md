> Fuente: Solemne 1 corregida (Parte I del compendio de la Solemne 3).

## VI. Modelo lógico

### A. Modelo entidad-relación

El modelo ER [5] se dibuja en notación de Chen con **todos los atributos** de cada entidad. Las llaves primarias van subrayadas, los atributos derivados con borde punteado, las entidades débiles con rectángulo doble y sus relaciones identificadoras con rombo doble. La participación total se marca con línea doble y la cardinalidad (1 o N) se escribe junto a cada entidad.

![Modelo entidad-relación](figuras/fig_er.png)

**Fig. 3.** Modelo entidad-relación extendido (notación de Chen).

Clasificación de las entidades:

**TABLA 17.** CLASIFICACIÓN DE ENTIDADES FUERTES Y DÉBILES

| **Tipo** | **Entidades** | **Criterio** |
|---|---|---|
| Fuertes | Cliente, Veterinario, Cajero, Proveedor, Mascota, Prestacion, Producto, Cita, Ficha_Medica, Venta, Inventario, Historial_Responsable | Tienen un identificador propio que no depende de otra entidad. |
| Débiles | Detalle_Venta (dueños: Venta y Producto), Detalle_Prestacion (dueños: Venta y Prestacion) | No tienen identificador propio: se identifican por las llaves de sus dueños mediante relaciones identificadoras (rombo doble) y participación total. |

**Historial_Responsable** se clasifica como entidad fuerte con **dependencia de existencia** respecto de Mascota: un período de responsabilidad no tiene sentido sin su mascota (participación total, línea doble), pero se identifica por su propio ID_Historial y no por la llave de la mascota. En versiones anteriores se la llamó «débil» en el ER y «dependiente» en el modelo relacional; ahora se usa una sola clasificación en todo el documento. **Ficha_Medica** también es fuerte: depende de Cita para existir (N_Cita NOT NULL), pero tiene ID_Ficha propio y N_Cita es una llave alternativa.

Relaciones del modelo con su cardinalidad y participación:

**TABLA 18.** RELACIONES DEL MODELO ENTIDAD-RELACIÓN

| **Relación** | **Entidades** | **Cardinalidad** | **Participación** |
|---|---|---|---|
| Es responsable de | Cliente – Mascota | 1:N | Total de Mascota |
| Tiene historial | Mascota – Historial_Responsable | 1:N | Total de ambas (toda mascota tiene al menos un período) |
| Fue responsable en | Cliente – Historial_Responsable | 1:N | Total de Historial_Responsable |
| Asiste | Mascota – Cita | 1:N | Total de Cita |
| Atiende | Veterinario – Cita | 1:N | Total de Cita |
| Origina | Cita – Ficha_Medica | 1:1 (0..1 del lado de Ficha_Medica) | Total de Ficha_Medica; parcial de Cita |
| Firma | Veterinario – Ficha_Medica | 1:N | Total de Ficha_Medica |
| Realiza | Cliente – Venta | 1:N | Parcial de ambas (venta sin cliente) |
| Procesa | Cajero – Venta | 1:N | Total de Venta |
| Contiene (identificadora) | Venta, Producto – Detalle_Venta | N:M resuelta por entidad débil | Total de Detalle_Venta |
| Incluye (identificadora) | Venta, Prestacion – Detalle_Prestacion | N:M resuelta por entidad débil | Total de Detalle_Prestacion |
| Suministra | Proveedor – Producto | 1:N | Parcial de ambas |
| Registra movimiento | Producto – Inventario | 1:N | Total de Inventario |
| Origina entradas | Proveedor – Inventario | 1:N | Parcial (solo entradas) |

### B. Reglas de paso del modelo ER al modelo relacional

**TABLA 19.** REGLAS DE TRANSFORMACIÓN APLICADAS

| **Regla** | **Aplicación en el CVTM** |
|---|---|
| Cada entidad fuerte genera una tabla con su identificador como PK. | Cliente, Veterinario, Cajero, Proveedor, Mascota, Prestacion, Producto, Cita, Ficha_Medica, Venta, Inventario, Historial_Responsable. |
| Relación 1:N: la PK del lado 1 pasa como FK al lado N; NOT NULL si la participación del lado N es total. | Mascota.Rut_Cliente, Cita.ID_Mascota, Cita.Rut_Veterinario, Venta.Rut_Cajero, Inventario.ID_Producto, Ficha_Medica.Rut_Veterinario, Historial_Responsable.ID_Mascota y Rut_Cliente (NOT NULL); Venta.Rut_Cliente, Producto.Rut_Proveedor, Inventario.Rut_Proveedor (NULL, participación parcial). |
| Relación 1:1 con participación parcial de un lado: la FK va en el lado parcial-opcional y se declara UNIQUE. | Ficha_Medica.N_Cita NOT NULL UNIQUE. |
| Relación N:M (o entidad débil): tabla propia cuya PK es la unión de las PK de los dueños, que además son FK. | Detalle_Venta (ID_Venta, ID_Producto); Detalle_Prestacion (ID_Venta, ID_Prestacion). |
| Atributo derivado: no se almacena salvo justificación; si se almacena se declara como tal. | Cita.Bloque_Activo (columna generada), Venta.Monto_Venta y Detalle_Prestacion.Subtotal (sección VI.G.6). |

### C. Modelo relacional en notación Crow's Foot

El diagrama final muestra las 14 tablas con cada atributo, su tipo y su rol: PK (llave primaria), FK (llave foránea), UQ (llave alternativa o secundaria), NN (NOT NULL) y GEN (columna generada). Cada una de las 16 relaciones indica en ambos extremos la cardinalidad mínima y máxima con el símbolo de pata de gallo y con texto (por ejemplo, 1..1 y 0..N). Las líneas continuas son relaciones identificadoras (la FK forma parte de la PK) y las punteadas, no identificadoras.

![Modelo relacional en notación Crow's Foot](figuras/fig_crowsfoot.png)

**Fig. 4.** Modelo relacional en notación Crow's Foot de veterinaria_db (14 tablas, 16 llaves foráneas).

### D. Esquema relacional

Notación: la PK va subrayada en el diagrama y se indica entre paréntesis después de «PK»; «AK» es una llave alternativa (UNIQUE) y «FK» una llave foránea con su tabla destino.

**TABLA 20.** ESQUEMA RELACIONAL CON LLAVES PRIMARIAS, ALTERNATIVAS Y FORÁNEAS

| **Tabla** | **PK** | **Llaves alternativas (AK)** | **Llaves foráneas (FK)** | **Otros atributos** |
|---|---|---|---|---|
| Cliente | Rut_Cliente | — | — | Nombre, Correo_Electronico, Telefono |
| Veterinario | Rut_Veterinario | — | — | Nombre, Especialidad, Telefono |
| Cajero | Rut_Cajero | — | — | Nombre, Turno |
| Proveedor | Rut_Proveedor | — | — | Nombre_Proveedor, Telefono, Correo_Electronico, Direccion |
| Mascota | ID_Mascota | — | Rut_Cliente → Cliente | Nombre, Especie, Raza, Fecha_Nacimiento, Sexo |
| Historial_Responsable | ID_Historial | (ID_Mascota, Fecha_Inicio) propuesta | ID_Mascota → Mascota; Rut_Cliente → Cliente | Fecha_Inicio, Fecha_Fin |
| Prestacion | ID_Prestacion | — | — | Nombre_Prestacion, Descripcion, Precio, Duracion_Min |
| Producto | ID_Producto | — | Rut_Proveedor → Proveedor | Nombre_Producto, Precio_Unitario, Stock, Fecha_Vencimiento |
| Cita | N_Cita | (Rut_Veterinario, Bloque_Activo) | ID_Mascota → Mascota; Rut_Veterinario → Veterinario | Fecha_Hora, Estado, Bloque_Activo (generada) |
| Venta | ID_Venta | — | Rut_Cliente → Cliente; Rut_Cajero → Cajero | Fecha_Pago, Monto_Venta, Forma_Pago |
| Ficha_Medica | ID_Ficha | N_Cita | N_Cita → Cita; Rut_Veterinario → Veterinario | Diagnostico, Tratamiento, Observaciones, Fecha_Registro |
| Inventario | ID_Movimiento | — | ID_Producto → Producto; Rut_Proveedor → Proveedor | Tipo_Movimiento, Cantidad, Fecha_Movimiento |
| Detalle_Venta | (ID_Venta, ID_Producto) | — | ID_Venta → Venta; ID_Producto → Producto | Cantidad, Subtotal |
| Detalle_Prestacion | (ID_Venta, ID_Prestacion) | — | ID_Venta → Venta; ID_Prestacion → Prestacion | Cantidad, Precio_Aplicado, Subtotal |

### E. Cardinalidades mínimas y máximas

Para cada llave foránea se indica cuántas filas de la tabla padre corresponden a una fila hija (columna «lado padre») y cuántas filas hijas puede tener una fila padre (columna «lado hijo»). Un mínimo 0 en el lado padre equivale a una FK que admite NULL.

**TABLA 21.** CARDINALIDAD MÍNIMA Y MÁXIMA DE LAS 16 LLAVES FORÁNEAS

| **N.º** | **FK (hijo → padre)** | **Lado padre** | **Lado hijo** | **Tipo** | **ON DELETE** |
|---|---|---|---|---|---|
| 1 | Mascota.Rut_Cliente → Cliente | 1..1 | 0..N | No identificadora | RESTRICT |
| 2 | Historial_Responsable.ID_Mascota → Mascota | 1..1 | 1..N | No identificadora | RESTRICT |
| 3 | Historial_Responsable.Rut_Cliente → Cliente | 1..1 | 0..N | No identificadora | RESTRICT |
| 4 | Cita.ID_Mascota → Mascota | 1..1 | 0..N | No identificadora | RESTRICT |
| 5 | Cita.Rut_Veterinario → Veterinario | 1..1 | 0..N | No identificadora | RESTRICT |
| 6 | Ficha_Medica.N_Cita → Cita | 1..1 | 0..1 | No identificadora (UNIQUE) | RESTRICT |
| 7 | Ficha_Medica.Rut_Veterinario → Veterinario | 1..1 | 0..N | No identificadora | RESTRICT |
| 8 | Producto.Rut_Proveedor → Proveedor | 0..1 | 0..N | No identificadora | SET NULL |
| 9 | Inventario.ID_Producto → Producto | 1..1 | 0..N | No identificadora | RESTRICT |
| 10 | Inventario.Rut_Proveedor → Proveedor | 0..1 | 0..N | No identificadora | SET NULL |
| 11 | Venta.Rut_Cliente → Cliente | 0..1 | 0..N | No identificadora | SET NULL |
| 12 | Venta.Rut_Cajero → Cajero | 1..1 | 0..N | No identificadora | RESTRICT |
| 13 | Detalle_Venta.ID_Venta → Venta | 1..1 | 0..N | Identificadora | RESTRICT |
| 14 | Detalle_Venta.ID_Producto → Producto | 1..1 | 0..N | Identificadora | RESTRICT |
| 15 | Detalle_Prestacion.ID_Venta → Venta | 1..1 | 0..N | Identificadora | RESTRICT |
| 16 | Detalle_Prestacion.ID_Prestacion → Prestacion | 1..1 | 0..N | Identificadora | RESTRICT |

El mínimo 1 del lado hijo en la relación 2 (toda mascota tiene al menos un período en Historial_Responsable) y la exigencia de que cada venta tenga al menos una línea de detalle no se pueden expresar con una llave foránea: se garantizan en las transacciones de UC2 y UC9 (RN-02 y RN-13).

### F. Tipos de llaves

**TABLA 22.** TIPOS DE LLAVES DEL MODELO

| **Tipo de llave** | **Definición** | **En el modelo** |
|---|---|---|
| Superllave | Conjunto de atributos que identifica una fila. | Toda llave candidata más cualquier atributo, por ejemplo (N_Cita, Estado). |
| Llave candidata | Superllave mínima. | Ficha_Medica: ID_Ficha y N_Cita. Historial_Responsable: ID_Historial y (ID_Mascota, Fecha_Inicio) por RN-03. Cliente: Rut_Cliente. |
| Llave primaria (PK) | Candidata elegida para identificar la fila. | Las 14 PK de la tabla anterior; las de los detalles son compuestas. |
| Llave alternativa o secundaria (AK) | Candidata no elegida como PK; se declara UNIQUE. | Ficha_Medica.N_Cita (uq_ficha_cita); (Rut_Veterinario, Bloque_Activo) en Cita (uq_cita_vet_bloque), que admite NULL para liberar bloques; se propone UNIQUE (ID_Mascota, Fecha_Inicio) en Historial_Responsable. |
| Llave foránea (FK) | Atributo que referencia la PK de otra tabla. | 16 FK (tabla anterior). |
| Llave sustituta | Identificador artificial sin significado de negocio. | ID_Mascota, ID_Historial, N_Cita, ID_Ficha, ID_Venta, ID_Producto, ID_Prestacion, ID_Movimiento (AUTO_INCREMENT). Los RUT son llaves naturales. |
| Índice de búsqueda | Estructura de acceso que no impone unicidad. | Índices de InnoDB sobre cada FK; idx_producto_nombre sobre Producto(Nombre_Producto) (Solemne 2). |

### G. Normalización hasta la tercera forma normal

La normalización parte de la planilla que hoy usa el CVTM y la descompone paso a paso. Una dependencia funcional X → Y significa que cada valor de X determina un único valor de Y. Se usan las formas normales clásicas [5]: 1FN (valores atómicos, sin grupos repetitivos), 2FN (1FN sin dependencias parciales de la llave) y 3FN (2FN sin dependencias transitivas entre atributos no llave).

#### 1. Relación sin normalizar (planilla actual)

La planilla del CVTM registra en una fila por cita los datos del cliente, la mascota, el veterinario y la ficha, y en celdas con varios valores las prestaciones y productos cobrados. Una hoja aparte registra los movimientos de stock. Ejemplo con los datos de prueba:

**TABLA 23.** EXTRACTO DE LA PLANILLA SIN NORMALIZAR

| **N_Cita** | **Fecha_Hora** | **Cliente (RUT, nombre, fono)** | **Mascota** | **Veterinario** | **Diagnóstico** | **Prestaciones** | **Productos** | **Venta** |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10/2026 10:00 | 15.420.311-8, Carlos Mendoza, +56911223344 | Max, Canino | 14.890.123-4, Dra. Camila Rojas | Dermatitis alérgica | Consulta $20.000 ×1 | Bravecto $32.000 ×1 | 1; $52.000; Débito; Gonzalo Pérez |
| 2 | 10/10/2026 11:30 | 18.734.902-5, Valentina Silva, +56922334455 | Luna, Felino | 14.890.123-4, Dra. Camila Rojas | Control sano | Vacuna séxtuple $18.000 ×1 | Shampoo $12.500 ×1 | 2; $30.500; Efectivo; Gonzalo Pérez |

Esquema de la planilla (las llaves {} marcan grupos repetitivos):

R0(N_Cita, Fecha_Hora, Estado, Rut_Cliente, Nombre_Cliente, Correo, Telefono_Cliente, ID_Mascota, Nombre_Mascota, Especie, Raza, Fecha_Nacimiento, Sexo, Rut_Veterinario, Nombre_Vet, Especialidad, Telefono_Vet, ID_Ficha, Diagnostico, Tratamiento, Observaciones, Fecha_Registro, Rut_Vet_Firma, ID_Venta, Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cajero, Nombre_Cajero, Turno, {ID_Prestacion, Nombre_Prestacion, Descripcion, Precio, Duracion_Min, Cant_Prest, Precio_Aplicado, Subtotal_Prest}, {ID_Producto, Nombre_Producto, Precio_Unitario, Stock, Fecha_Vencimiento, Rut_Proveedor, Nombre_Proveedor, Telefono_Prov, Correo_Prov, Direccion, Cant_Prod, Subtotal_Prod})

M0(ID_Movimiento, ID_Producto, Nombre_Producto, Precio_Unitario, Stock, Tipo_Movimiento, Cantidad, Fecha_Movimiento, Rut_Proveedor, Nombre_Proveedor, Telefono_Prov, Correo_Prov, Direccion)

Anomalías: para cambiar el teléfono de Carlos hay que editar todas sus filas (actualización); no se puede registrar un producto que aún no se vende (inserción); al borrar la única cita de Rocky se pierden los datos de Rocky y de su dueño (eliminación). Además, Max y Luna se atienden con la misma veterinaria, cuyo nombre queda repetido.

#### 2. Dependencias funcionales

**TABLA 24.** DEPENDENCIAS FUNCIONALES IDENTIFICADAS

| **N.º** | **Dependencia funcional** | **Origen en el negocio** |
|---|---|---|
| DF1 | Rut_Cliente → Nombre_Cliente, Correo, Telefono_Cliente | El RUT identifica a la persona. |
| DF2 | ID_Mascota → Nombre_Mascota, Especie, Raza, Fecha_Nacimiento, Sexo, Rut_Cliente | Cada mascota tiene un responsable vigente (en un instante dado). |
| DF3 | Rut_Veterinario → Nombre_Vet, Especialidad, Telefono_Vet | El RUT identifica al veterinario. |
| DF4 | N_Cita → Fecha_Hora, Estado, ID_Mascota, Rut_Veterinario | La cita es de una mascota con un veterinario. |
| DF5 | ID_Ficha → Diagnostico, Tratamiento, Observaciones, Fecha_Registro, N_Cita, Rut_Vet_Firma | La ficha registra una atención. |
| DF6 | N_Cita → ID_Ficha | Una cita tiene a lo más una ficha (RN-09); por eso N_Cita también es candidata en la ficha. |
| DF7 | ID_Venta → Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, Rut_Cajero | La venta tiene una fecha, un pago y un cajero. |
| DF8 | Rut_Cajero → Nombre_Cajero, Turno | El RUT identifica al cajero. |
| DF9 | ID_Prestacion → Nombre_Prestacion, Descripcion, Precio, Duracion_Min | Catálogo de prestaciones. |
| DF10 | ID_Producto → Nombre_Producto, Precio_Unitario, Stock, Fecha_Vencimiento, Rut_Proveedor | Catálogo de productos con un vencimiento por producto (RN-11). |
| DF11 | Rut_Proveedor → Nombre_Proveedor, Telefono_Prov, Correo_Prov, Direccion | El RUT identifica al proveedor. |
| DF12 | (ID_Venta, ID_Prestacion) → Cant_Prest, Precio_Aplicado, Subtotal_Prest | Línea de prestación de una venta. |
| DF13 | (ID_Venta, ID_Producto) → Cant_Prod, Subtotal_Prod | Línea de producto de una venta. |
| DF14 | ID_Movimiento → ID_Producto, Tipo_Movimiento, Cantidad, Fecha_Movimiento, Rut_Proveedor | Cada movimiento afecta a un producto. |
| DF15 | (Cant_Prest, Precio_Aplicado) → Subtotal_Prest | Cálculo del subtotal (atributo derivado). |
| DF16 | (Estado, Fecha_Hora) → Bloque_Activo | Cálculo del bloque ocupado (atributo derivado, solo nivel físico). |

Precio_Aplicado no depende de ID_Prestacion: es el precio cobrado ese día y puede diferir del precio vigente (RN-14). Por la misma razón, Subtotal_Prod no se deduce de Precio_Unitario. **Responsable en el tiempo:** DF2 vale solo para el responsable vigente. Para conocer el responsable en cualquier fecha se requiere la dependencia (ID_Mascota, Fecha_Inicio) → Rut_Cliente, Fecha_Fin, que da origen a Historial_Responsable.

#### 3. Primera forma normal (1FN)

Se eliminan los grupos repetitivos de R0: cada prestación y cada producto cobrado pasa a una fila propia, y las celdas con varios valores (por ejemplo «Carlos Mendoza, +56911223344») se separan en atributos atómicos. Se obtienen cuatro relaciones con su llave candidata:

R1_Atencion(N_Cita, Fecha_Hora, Estado, ID_Mascota, …mascota, Rut_Cliente, …cliente, Rut_Veterinario, …veterinario, ID_Ficha, …ficha, Rut_Vet_Firma) llave: N_Cita

R2_LineaProducto(ID_Venta, ID_Producto, Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, …cliente, Rut_Cajero, …cajero, …producto, Rut_Proveedor, …proveedor, Cant_Prod, Subtotal_Prod) llave: (ID_Venta, ID_Producto)

R3_LineaPrestacion(ID_Venta, ID_Prestacion, Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, …cliente, Rut_Cajero, …cajero, …prestación, Cant_Prest, Precio_Aplicado, Subtotal_Prest) llave: (ID_Venta, ID_Prestacion)

R4_Movimiento(ID_Movimiento, ID_Producto, …producto, Tipo_Movimiento, Cantidad, Fecha_Movimiento, Rut_Proveedor, …proveedor) llave: ID_Movimiento

Todas están en 1FN, pero conservan redundancia: los datos de la venta se repiten en cada línea.

#### 4. Segunda forma normal (2FN)

Solo R2 y R3 tienen llave compuesta, y en ambas hay **dependencias parciales**: ID_Venta → Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, Rut_Cajero (DF7), ID_Producto → datos del producto (DF10) e ID_Prestacion → datos de la prestación (DF9). Se separan:

**TABLA 25.** ELIMINACIÓN DE DEPENDENCIAS PARCIALES

| **Relación origen** | **Dependencia parcial** | **Relaciones resultantes** |
|---|---|---|
| R2, R3 | ID_Venta → Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, …cliente, Rut_Cajero, …cajero | V2(ID_Venta, Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, …cliente, Rut_Cajero, …cajero) |
| R2 | ID_Producto → Nombre_Producto, Precio_Unitario, Stock, Fecha_Vencimiento, Rut_Proveedor, …proveedor | P2(ID_Producto, Nombre_Producto, Precio_Unitario, Stock, Fecha_Vencimiento, Rut_Proveedor, …proveedor) |
| R3 | ID_Prestacion → Nombre_Prestacion, Descripcion, Precio, Duracion_Min | Prestacion(ID_Prestacion, Nombre_Prestacion, Descripcion, Precio, Duracion_Min) |
| R2 (resto) | — | Detalle_Venta(ID_Venta, ID_Producto, Cantidad, Subtotal) |
| R3 (resto) | — | Detalle_Prestacion(ID_Venta, ID_Prestacion, Cantidad, Precio_Aplicado, Subtotal) |

R1 y R4 tienen llave simple, por lo que ya están en 2FN.

#### 5. Tercera forma normal (3FN)

Se eliminan las **dependencias transitivas** (llave → atributo no llave → otro atributo no llave):

**TABLA 26.** ELIMINACIÓN DE DEPENDENCIAS TRANSITIVAS

| **Relación** | **Dependencia transitiva** | **Descomposición** |
|---|---|---|
| R1_Atencion | N_Cita → ID_Mascota → datos de la mascota y Rut_Cliente; Rut_Cliente → datos del cliente | Cita(N_Cita, Fecha_Hora, Estado, ID_Mascota, Rut_Veterinario); Mascota(ID_Mascota, Nombre, Especie, Raza, Fecha_Nacimiento, Sexo, Rut_Cliente); Cliente(Rut_Cliente, Nombre, Correo_Electronico, Telefono) |
| R1_Atencion | N_Cita → Rut_Veterinario → datos del veterinario | Veterinario(Rut_Veterinario, Nombre, Especialidad, Telefono) |
| R1_Atencion | N_Cita → ID_Ficha → diagnóstico, tratamiento, observaciones, fecha y firmante | Ficha_Medica(ID_Ficha, Diagnostico, Tratamiento, Observaciones, Fecha_Registro, N_Cita, Rut_Veterinario) |
| V2 | ID_Venta → Rut_Cajero → Nombre_Cajero, Turno; ID_Venta → Rut_Cliente → datos del cliente | Venta(ID_Venta, Fecha_Pago, Monto_Venta, Forma_Pago, Rut_Cliente, Rut_Cajero); Cajero(Rut_Cajero, Nombre, Turno) |
| P2, R4 | ID_Producto → Rut_Proveedor → datos del proveedor; ID_Movimiento → ID_Producto → datos del producto | Producto(ID_Producto, Nombre_Producto, Precio_Unitario, Stock, Fecha_Vencimiento, Rut_Proveedor); Proveedor(Rut_Proveedor, Nombre_Proveedor, Telefono, Correo_Electronico, Direccion); Inventario(ID_Movimiento, ID_Producto, Tipo_Movimiento, Cantidad, Fecha_Movimiento, Rut_Proveedor) |
| Mascota (en el tiempo) | El responsable cambia: (ID_Mascota, Fecha_Inicio) → Rut_Cliente, Fecha_Fin | Historial_Responsable(ID_Historial, ID_Mascota, Rut_Cliente, Fecha_Inicio, Fecha_Fin) |

El resultado son exactamente las **14 tablas** del modelo relacional (sección VI.D). En cada una, todo atributo no llave depende de la llave completa y solo de ella.

#### 6. Atributos derivados y desnormalización controlada

Tres atributos del esquema físico dependen de otros atributos y, en sentido estricto, introducen una dependencia que no pasa por la llave. Se declaran explícitamente y se justifican:

**TABLA 27.** ATRIBUTOS DERIVADOS ALMACENADOS

| **Atributo** | **Se deriva de** | **Decisión y justificación** | **Control** |
|---|---|---|---|
| Cita.Bloque_Activo | (Estado, Fecha_Hora) — DF16 | No pertenece al modelo lógico: la relación Cita lógica (N_Cita, Fecha_Hora, Estado, ID_Mascota, Rut_Veterinario) está en 3FN. Se agrega en el nivel físico como columna generada para poder declarar el UNIQUE que impide colisiones (RN-05). | La calcula el motor (GENERATED STORED); nadie puede escribirla, por lo que no hay anomalía de actualización. |
| Detalle_Prestacion.Subtotal | (Cantidad, Precio_Aplicado) — DF15 | Se almacena el importe efectivamente cobrado en la línea, que es el valor que usa el cierre de caja y los reportes. | La transacción de venta lo calcula; la limitación L1 de la Solemne 2 documenta que el DDL no lo verifica. |
| Venta.Monto_Venta | Suma de los Subtotal de sus líneas (otras tablas) | Se guarda el total al cerrar la venta porque es el monto pagado por el cliente, se usa en el cierre de caja diario, en la vista de integración y en la vista materializada de ingresos; recalcularlo en cada reporte sumaría miles de líneas. | RN-13 y la consulta de conciliación Q10, que debe devolver vacío. |

Detalle_Venta.Subtotal **no** es derivado dentro de su tabla: la tabla no guarda el precio unitario cobrado y Producto.Precio_Unitario puede cambiar después de la venta (RN-14). Por eso es un hecho propio de la línea y Detalle_Venta está en 3FN.

#### 7. Revisión de la forma normal de Boyce-Codd (FNBC)

Una relación está en FNBC si todo determinante es llave candidata. Excluyendo los atributos derivados anteriores, se cumple en las 14 tablas: en Ficha_Medica los determinantes son ID_Ficha y N_Cita, ambos candidatos; en Historial_Responsable, ID_Historial y (ID_Mascota, Fecha_Inicio); en los detalles, la llave compuesta; en el resto, la llave primaria. No hay dependencias entre atributos que formen parte de distintas llaves, por lo que el diseño lógico está en 3FN y en FNBC.
