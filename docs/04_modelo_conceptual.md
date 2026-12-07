> Fuente: Solemne 1 corregida (Parte I del compendio de la Solemne 3).

## V. Modelo conceptual

### A. Diagrama de casos de uso

El diagrama representa a los seis actores que operan el sistema (Recepcionista, Cajero, Veterinario, Encargado de tienda, Administrador y Cliente) y los 14 casos de uso derivados de RF-01 a RF-10. Proveedor y Auxiliar veterinario no se dibujan porque no inician casos de uso. Las relaciones «include» son pasos obligatorios: UC3 incluye UC4, y UC9 incluye UC10 y UC11. La relación «extend» va desde UC7 hacia UC5 con la condición [si se requiere]: el Veterinario puede consultar el historial durante la atención, pero UC5 se completa sin él.

![Diagrama de casos de uso](figuras/fig_casos_uso.png)

**Fig. 1.** Diagrama de casos de uso del sistema CVTM.

### B. Casos de uso extendidos

Cada caso de uso tiene su ficha con actor, precondiciones, postcondiciones, flujo normal, término normal, flujos alternativos y término alternativo. Los flujos alternativos se numeran con el paso del flujo normal donde se originan (por ejemplo, 2a ocurre en el paso 2). Los códigos de error son los de MySQL: 1062 (llave duplicada), 1452 (llave foránea inexistente), 3819 (CHECK) y 1142 (privilegio denegado).

#### UC1. Registrar Cliente (RF-01)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Recepcionista |
| Descripción | Registra a una persona responsable de mascotas para poder asociarle mascotas, citas y compras. |
| Precondiciones | • La Recepcionista inició sesión con rol_recepcionista.<br>• El RUT del cliente no existe en Cliente. |
| Postcondiciones | • Existe una fila nueva en Cliente con RUT, nombre y datos de contacto.<br>• El cliente queda disponible para UC2 y UC9. |
| Flujo normal | 1. La Recepcionista ingresa RUT, nombre, correo y teléfono.<br>2. El sistema valida el formato del RUT y que el nombre no esté vacío.<br>3. El sistema inserta el cliente.<br>4. El sistema confirma el registro. |
| Término normal | Cliente registrado. |
| Flujos alternativos | 2a. El RUT tiene formato inválido o falta el nombre: el sistema indica el campo y no inserta.<br>3a. El RUT ya existe (llave primaria duplicada, error 1062): el sistema ofrece abrir el cliente existente para actualizar sus datos. |
| Término alternativo | No se crea ningún cliente. |
| Reglas y tablas | RN-04 · Cliente |

#### UC2. Registrar Mascota y Responsable (RF-02)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Recepcionista |
| Descripción | Registra una mascota con su responsable vigente y gestiona los cambios de responsable sin perder la historia. |
| Precondiciones | • El cliente responsable existe en Cliente (UC1). |
| Postcondiciones | • Existe una fila en Mascota con Rut_Cliente del responsable.<br>• Existe un período en Historial_Responsable con ese cliente, Fecha_Inicio = fecha de registro y Fecha_Fin nula. |
| Flujo normal | 1. La Recepcionista busca al cliente por RUT.<br>2. Ingresa nombre, especie, raza, fecha de nacimiento y sexo.<br>3. El sistema inserta la mascota con el RUT del cliente.<br>4. El sistema abre el período vigente en Historial_Responsable en la misma transacción. |
| Término normal | Mascota registrada con su responsable vigente. |
| Flujos alternativos | 1a. El RUT no existe: el sistema ofrece ejecutar UC1; si se fuerza la inserción, la FK la rechaza (error 1452).<br>2a. Falta el nombre de la mascota: el sistema rechaza el registro.<br>3a. Cambio de responsable de una mascota existente: el sistema cierra el período vigente con Fecha_Fin, inserta un período nuevo con el nuevo cliente y actualiza Mascota.Rut_Cliente, todo en una transacción (RN-02, RN-03).<br>3b. Corrección de un RUT mal digitado: se aplica el mismo procedimiento de 3a. |
| Término alternativo | No se crea la mascota, o el responsable cambia sin borrar períodos anteriores. |
| Reglas y tablas | RN-01, RN-02, RN-03 · Mascota, Historial_Responsable |

#### UC3. Gestionar Citas (RF-03)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Recepcionista; Cliente (solicita desde la aplicación) |
| Descripción | Agenda, confirma, reagenda, cancela y cierra las citas de las mascotas. |
| Precondiciones | • La mascota y el veterinario existen.<br>• La fecha y hora no están en el pasado (RN-07).<br>• El veterinario no alcanzó 15 citas ese día (RN-06). |
| Postcondiciones | • Existe una cita en Cita con su estado.<br>• Mientras está activa ocupa el bloque del veterinario (Bloque_Activo no nulo). |
| Flujo normal | 1. El actor elige mascota, veterinario, fecha y hora.<br>2. El sistema ejecuta UC4 «include».<br>3. El sistema inserta la cita en estado pendiente (DEFAULT).<br>4. La Recepcionista la confirma (confirmada).<br>5. El día de la atención la cita queda atendida (UC5) o ausente. |
| Término normal | Cita registrada y cerrada con un estado final. |
| Flujos alternativos | 2a. El bloque está ocupado: el sistema propone otro horario; si se intenta insertar, el motor lo rechaza (error 1062 por uq_cita_vet_bloque).<br>3a. Fecha pasada o máximo diario alcanzado: la capa de lógica rechaza el agendamiento.<br>4a. Cancelación: la cita pasa a cancelada, Bloque_Activo queda nulo y el bloque se libera.<br>5a. La mascota no llega: la cita pasa a ausente y también libera el bloque.<br>5b. Se intenta un estado fuera de la lista: chk_cita_estado lo rechaza (error 3819). |
| Término alternativo | Cita no creada, o cerrada como cancelada o ausente. |
| Reglas y tablas | RN-05, RN-06, RN-07, RN-08 · Cita |

#### UC4. Verificar Disponibilidad Vet. (RF-03 (incluido en UC3))

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Recepcionista (a través de UC3) |
| Descripción | Informa si un veterinario tiene libre un bloque horario. |
| Precondiciones | • Se indicó veterinario, fecha y hora. |
| Postcondiciones | • El sistema informa si el bloque está libre. No modifica datos. |
| Flujo normal | 1. El sistema busca citas del veterinario en esa fecha y hora con estado distinto de cancelada y ausente.<br>2. No encuentra ninguna.<br>3. Informa que el horario está disponible. |
| Término normal | Horario disponible. |
| Flujos alternativos | 2a. Existe una cita activa en el bloque: informa que está ocupado y muestra los veterinarios libres a esa hora (consulta Q5). |
| Término alternativo | Horario ocupado; la base no cambia. |
| Reglas y tablas | RN-05 · Cita, Veterinario |

#### UC5. Registrar Atención Clínica (RF-04)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Veterinario |
| Descripción | Registra la atención de una cita y crea su ficha médica. |
| Precondiciones | • Existe una cita de la mascota en estado confirmada o pendiente (ingreso sin agenda previa). |
| Postcondiciones | • Existe una ficha en Ficha_Medica asociada a la cita.<br>• La cita queda atendida. |
| Flujo normal | 1. El Veterinario abre la cita del día.<br>2. Registra la atención y el sistema crea la ficha con N_Cita.<br>3. Se ejecuta UC6 para completar la ficha.<br>4. El sistema cambia la cita a atendida. |
| Término normal | Atención registrada y cita cerrada. |
| Flujos alternativos | 1a. Antes de registrar, el Veterinario necesita antecedentes: se ejecuta UC7 «extend» y luego continúa en 2.<br>1b. La cita está cancelada o ausente: el sistema no permite registrar la atención.<br>2a. La cita ya tiene ficha (uq_ficha_cita, relación 1 a 0..1): se edita la existente en vez de crear otra.<br>3a. Falta el diagnóstico (NOT NULL): no se guarda la ficha. |
| Término alternativo | Atención no registrada; la cita mantiene su estado. |
| Reglas y tablas | RN-08, RN-09 · Cita, Ficha_Medica |

#### UC6. Registrar Dx / Tto. / Vacunación (RF-05)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Veterinario |
| Descripción | Completa la ficha con diagnóstico, tratamiento, vacunación o procedimiento y observaciones. |
| Precondiciones | • Existe la ficha de la atención (UC5). |
| Postcondiciones | • Ficha_Medica contiene diagnóstico, tratamiento, observaciones y Fecha_Registro. |
| Flujo normal | 1. El Veterinario ingresa el diagnóstico.<br>2. Ingresa el tratamiento, la vacuna aplicada o el procedimiento.<br>3. Agrega observaciones si corresponde.<br>4. El sistema guarda y registra Fecha_Registro. |
| Término normal | Ficha completa. |
| Flujos alternativos | 1a. Diagnóstico vacío: el sistema rechaza el guardado.<br>2a. No hubo tratamiento: el campo queda nulo y se explica en observaciones.<br>2b. Un texto supera 255 caracteres: el sistema pide resumirlo. |
| Término alternativo | Ficha sin cambios o con tratamiento nulo. |
| Reglas y tablas | RN-09 · Ficha_Medica. La vacunación se registra dentro de la atención; no hay calendario de vacunas pendientes (fuera del alcance). |

#### UC7. Consultar Historial Clínico (RF-04)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Veterinario; Cliente (solo sus mascotas) |
| Descripción | Muestra las atenciones de una mascota ordenadas por fecha. Extiende UC5 cuando el Veterinario lo consulta durante la atención. |
| Precondiciones | • La mascota existe.<br>• El Cliente solo accede a mascotas de las que es responsable vigente (capa de lógica). |
| Postcondiciones | • El actor ve fecha, diagnóstico, tratamiento y veterinario de cada atención. No modifica datos. |
| Flujo normal | 1. El actor selecciona la mascota.<br>2. El sistema reúne Mascota, Cita, Ficha_Medica y Veterinario (consulta Q1).<br>3. Muestra las atenciones ordenadas por fecha. |
| Término normal | Historial mostrado. |
| Flujos alternativos | 2a. La mascota no tiene atenciones: el sistema informa que no hay historial.<br>1a. El Cliente pide una mascota que no es suya: la capa de lógica deniega la consulta. |
| Término alternativo | Consulta vacía o denegada. |
| Reglas y tablas | RN-12 · Mascota, Cita, Ficha_Medica, Veterinario |

#### UC8. Firmar Ficha Clínica (RF-04)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Veterinario |
| Descripción | Registra qué veterinario firma la ficha, que puede ser distinto del que atendió la cita. |
| Precondiciones | • La ficha está completa (UC6). |
| Postcondiciones | • Ficha_Medica.Rut_Veterinario identifica al veterinario que firma. |
| Flujo normal | 1. El Veterinario revisa la ficha.<br>2. Confirma la firma.<br>3. El sistema guarda su RUT en la ficha. |
| Término normal | Ficha firmada. |
| Flujos alternativos | 1a. La ficha está incompleta: el sistema no permite firmar.<br>3a. El RUT no existe en Veterinario: la FK rechaza la firma (error 1452). |
| Término alternativo | Ficha sin firmar. |
| Reglas y tablas | RN-12 · Ficha_Medica, Veterinario |

#### UC9. Registrar Venta (RF-07)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Cajero; Cliente (compra) |
| Descripción | Registra una venta de productos y prestaciones con su pago y el descuento de stock en una sola transacción. |
| Precondiciones | • El Cajero inició sesión con rol_cajero.<br>• Los productos y prestaciones existen; los productos tienen stock. |
| Postcondiciones | • Existe una fila en Venta con Rut_Cajero y sus líneas en Detalle_Venta o Detalle_Prestacion.<br>• Monto_Venta es la suma de los subtotales.<br>• El stock de cada producto vendido se descontó y quedó una salida en Inventario. |
| Flujo normal | 1. El Cajero inicia la venta e identifica al cliente si lo hay.<br>2. Agrega productos y prestaciones con sus cantidades.<br>3. El sistema guarda Precio_Aplicado y calcula subtotales y Monto_Venta.<br>4. Se ejecuta UC10 «include» (pago).<br>5. Se ejecuta UC11 «include» para descontar el stock y registrar la salida.<br>6. El sistema confirma la transacción (COMMIT). |
| Término normal | Venta confirmada. |
| Flujos alternativos | 1a. Venta sin cliente identificado: Rut_Cliente queda nulo.<br>2a. La cantidad supera el stock: el sistema rechaza la línea.<br>4a. El pago falla: se ejecuta ROLLBACK; no queda venta ni descuento de stock. |
| Término alternativo | Venta no registrada; la base no cambia. |
| Reglas y tablas | RN-10, RN-13, RN-14 · Venta, Detalle_Venta, Detalle_Prestacion, Producto, Inventario |

#### UC10. Registrar Pago (RF-07 (incluido en UC9))

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Cajero |
| Descripción | Registra la forma de pago y la fecha de la venta. |
| Precondiciones | • La venta tiene su monto calculado. |
| Postcondiciones | • Venta guarda Fecha_Pago, Monto_Venta, Forma_Pago y Rut_Cajero. |
| Flujo normal | 1. El Cajero elige la forma de pago.<br>2. Recibe el pago.<br>3. El sistema guarda fecha, monto y forma de pago. |
| Término normal | Pago registrado. |
| Flujos alternativos | 2a. El pago es rechazado: se vuelve a UC9 para elegir otro medio o cancelar la venta.<br>3a. Falta Rut_Cajero (NOT NULL): el sistema rechaza el registro. |
| Término alternativo | Pago no registrado. |
| Reglas y tablas | RN-13 · Venta, Cajero |

#### UC11. Gestionar Inventario y Abastecimiento (RF-06, RF-08)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Encargado de tienda (y UC9 para las salidas por venta) |
| Descripción | Registra entradas de proveedores y salidas de inventario, actualiza el stock y alerta stock bajo y vencimientos. |
| Precondiciones | • El producto existe.<br>• Para una entrada, el proveedor existe en Proveedor. |
| Postcondiciones | • Existe un movimiento en Inventario con fecha y hora.<br>• Producto.Stock quedó actualizado. |
| Flujo normal | 1. El Encargado elige el producto.<br>2. Registra una entrada (con proveedor) o una salida, con su cantidad.<br>3. El sistema inserta el movimiento.<br>4. El sistema actualiza Producto.Stock en la misma transacción.<br>5. El sistema muestra los productos con stock bajo o vencimiento cercano (consulta Q7). |
| Término normal | Inventario actualizado. |
| Flujos alternativos | 2a. Entrada sin proveedor: la capa de lógica la rechaza (RN-15).<br>2b. El proveedor no existe: se pide registrarlo primero.<br>4a. La salida dejaría stock negativo: chk_producto_stock la rechaza (error 3819) y se revierte el movimiento. |
| Término alternativo | Movimiento no registrado. |
| Reglas y tablas | RN-10, RN-11, RN-15 · Producto, Inventario, Proveedor |

#### UC12. Gestionar Usuarios y Permisos (RF-10)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Administrador |
| Descripción | Crea, modifica o bloquea usuarios y les asigna un rol con privilegios mínimos. |
| Precondiciones | • El Administrador inició sesión con privilegios de gestión de usuarios. |
| Postcondiciones | • El usuario tiene un rol cuyos privilegios coinciden con la matriz de la sección IV.H. |
| Flujo normal | 1. El Administrador elige crear, modificar o bloquear un usuario.<br>2. Asigna el rol (Veterinario, Recepcionista, Cajero, Encargado de tienda, Administrador o Auxiliar).<br>3. El sistema aplica CREATE USER y GRANT del rol. |
| Término normal | Usuario con rol asignado. |
| Flujos alternativos | 2a. El usuario ya existe: el sistema ofrece modificarlo.<br>2b. Se intenta otorgar un privilegio fuera de la matriz: se rechaza. |
| Término alternativo | Usuarios y permisos sin cambios. |
| Reglas y tablas | RN-12 · Usuarios y roles del SGBD (el modelo no tiene tabla de usuarios) |

#### UC13. Configurar Precios (RF-09)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Administrador |
| Descripción | Actualiza el precio de un producto o de una prestación. |
| Precondiciones | • El producto o la prestación existe. |
| Postcondiciones | • Producto.Precio_Unitario o Prestacion.Precio quedan actualizados.<br>• Las ventas pasadas no cambian. |
| Flujo normal | 1. El Administrador elige el producto o la prestación.<br>2. Ingresa el nuevo precio.<br>3. El sistema valida que sea mayor o igual a cero y lo guarda. |
| Término normal | Precio actualizado. |
| Flujos alternativos | 1a. El ítem no existe: el sistema ofrece crearlo.<br>3a. El precio es negativo: chk_producto_precio o chk_prestacion_precio lo rechaza (error 3819). |
| Término alternativo | Precio sin cambios. |
| Reglas y tablas | RN-14 · Producto, Prestacion |

#### UC14. Generar Reportes (RF-06, RF-07, RF-10)

| **Campo** | **Descripción** |
|---|---|
| Actor(es) | Administrador; Encargado de tienda (reportes de inventario) |
| Descripción | Genera reportes de ventas, ingresos por prestación, stock, vencimientos y abastecimiento. |
| Precondiciones | • El actor tiene SELECT sobre las tablas del reporte. |
| Postcondiciones | • El actor obtiene el reporte. No modifica datos. |
| Flujo normal | 1. El actor elige el reporte.<br>2. Indica el período o los filtros.<br>3. El sistema ejecuta la consulta (Q7–Q13) y muestra el resultado. |
| Término normal | Reporte generado. |
| Flujos alternativos | 1a. El actor no tiene permiso sobre las tablas: el motor deniega el acceso (error 1142).<br>3a. No hay datos en el período: el sistema muestra un reporte vacío. |
| Término alternativo | Reporte vacío o denegado. |
| Reglas y tablas | RN-12, RN-13 · Venta, detalles, Producto, Inventario, Prestacion |

### C. Diagrama de clases UML

El diagrama de clases muestra las 14 clases del dominio con sus atributos y tipos. Las asociaciones llevan nombre y multiplicidad en ambos extremos. Detalle_Venta y Detalle_Prestacion se dibujan como **clases de asociación**, unidas con línea punteada a la asociación muchos a muchos entre Venta y Producto y entre Venta y Prestacion, porque guardan atributos propios de la relación (cantidad, precio aplicado y subtotal). Los atributos derivados se marcan con «/»: /Bloque_Activo de Cita, /Monto_Venta de Venta y /Subtotal de Detalle_Prestacion. Los estados de Cita se representan con la enumeración EstadoCita. Las claves foráneas no se dibujan como atributos, porque en UML la referencia está dada por la asociación.

![Diagrama de clases UML](figuras/fig_clases.png)

**Fig. 2.** Diagrama de clases UML del dominio CVTM.

Multiplicidades principales y su justificación:

**TABLA 16.** MULTIPLICIDADES DEL DIAGRAMA DE CLASES

| **Asociación** | **Multiplicidad** | **Justificación** |
|---|---|---|
| Cliente – Mascota (es responsable vigente de) | 1 — 0..* | Una mascota tiene exactamente un responsable vigente; un cliente puede no tener mascotas (solo compra en la tienda). |
| Mascota – Historial_Responsable | 1 — 1..* | Toda mascota tiene al menos el período abierto al registrarla. |
| Cliente – Historial_Responsable (fue responsable en) | 1 — 0..* | Cada período corresponde a un cliente. |
| Mascota – Cita | 1 — 0..* | Una mascota puede no tener citas aún. |
| Veterinario – Cita (atiende) | 1 — 0..* | Cada cita tiene un veterinario asignado. |
| Cita – Ficha_Medica (origina) | 1 — 0..1 | Una cita cancelada, ausente o pendiente no tiene ficha; una atendida tiene una. |
| Veterinario – Ficha_Medica (firma) | 1 — 0..* | Quien firma puede ser distinto de quien atendió. |
| Cliente – Venta (realiza) | 0..1 — 0..* | Una venta de mesón puede no identificar al cliente. |
| Cajero – Venta (procesa) | 1 — 0..* | Toda venta la registra un cajero. |
| Venta – Producto vía Detalle_Venta | 0..*— 0..* | Una venta puede tener solo prestaciones; la restricción {al menos una línea} exige una línea en algún detalle. |
| Venta – Prestacion vía Detalle_Prestacion | 0..*— 0..* | Una venta puede tener solo productos. |
| Proveedor – Producto (suministra) | 0..1 — 0..* | Un producto puede no tener proveedor registrado. |
| Producto – Inventario (registra movimiento) | 1 — 0..* | Cada movimiento afecta a un producto. |
| Proveedor – Inventario (origina entradas) | 0..1 — 0..* | Solo las entradas tienen proveedor. |
