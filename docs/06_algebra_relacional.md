> Fuente: Solemne 1 corregida (Parte I del compendio de la Solemne 3).

## VII. Álgebra relacional

### A. Notación

Se usa la notación estándar del álgebra relacional y sus operadores extendidos de agregación y ordenamiento [5], [6].

**TABLA 28.** NOTACIÓN DE ÁLGEBRA RELACIONAL

| **Operador** | **Símbolo** | **Significado** |
|---|---|---|
| Selección | σ<sub>condición</sub>(R) | Filas de R que cumplen la condición. |
| Proyección | π<sub>atributos</sub>(R) | Columnas indicadas de R, sin duplicados. |
| Reunión theta | R ⋈<sub>θ</sub> S | Pares de filas de R y S que cumplen la condición θ. |
| Unión / diferencia | R ∪ S, R − S | Requieren relaciones compatibles (mismos atributos y dominios). |
| Renombrar | ρ<sub>T(A1, …, An)</sub>(R) | Cambia el nombre de la relación o de sus atributos. |
| Agregación | <sub>G</sub>γ<sub>F(A)</sub>(R) | Agrupa por G y aplica la función F (SUM, COUNT). |
| Ordenamiento | τ<sub>A ↓</sub>(R) | Ordena por A en forma descendente (operador extendido). |
| Asignación | T ← expresión | Guarda un resultado intermedio. |

Todas las reuniones se escriben como **reuniones theta con la condición explícita** (llave foránea = llave primaria). No se usa la reunión natural porque varias tablas comparten nombres de atributos que no representan la misma relación: Mascota, Cliente, Veterinario y Cajero tienen un atributo Nombre, y Cliente y Proveedor tienen Telefono y Correo_Electronico. Por ejemplo, Mascota ⋈ Cliente con reunión natural igualaría también Mascota.Nombre = Cliente.Nombre y, con los datos de prueba, devuelve 0 filas en vez de 3.

### B. Consultas por proceso

Cada proceso del negocio (sección IV.B) tiene al menos una consulta. Para cada una se indica el proceso, el requerimiento, la regla de negocio que la respalda, la pregunta, la expresión y el resultado. Los resultados se obtuvieron ejecutando la traducción SQL directa de cada expresión sobre los 42 datos de prueba de la Solemne 2 (script verificacion/verificar_algebra.py del repositorio).

**TABLA 29.** COBERTURA DE PROCESOS CON ÁLGEBRA RELACIONAL

| **Proceso** | **Consultas** | **Operadores usados** |
|---|---|---|
| P1. Clientes y mascotas | Q2, Q3 | σ, π, ⋈θ |
| P2. Citas | Q4, Q5 | σ, π, ⋈θ, − |
| P3. Atención clínica | Q1, Q6 | σ, π, ⋈θ |
| P4. Inventario y abastecimiento | Q7, Q8 | σ con ∨, π, ⋈θ |
| P5. Ventas y pagos | Q9, Q10, Q13 | σ, π, ⋈θ, γ, ρ |
| P6. Administración | Q11, Q12 | ∪, ρ, γ, τ |

#### Q1. Historial clínico de una mascota

**Proceso / RF / regla:** P3. Atención clínica · RF-04 · RN-09

**Pregunta:** ¿Qué atenciones tuvo Max (ID_Mascota = 1), con qué diagnóstico y tratamiento, y quién firmó cada ficha?

**Expresión:**

π<sub>Mascota.Nombre, Cita.Fecha_Hora, Ficha_Medica.Diagnostico, Ficha_Medica.Tratamiento, Veterinario.Nombre</sub> (

( ( σ<sub>Mascota.ID_Mascota = 1</sub>(Mascota) ⋈<sub>Mascota.ID_Mascota = Cita.ID_Mascota</sub> Cita )

⋈<sub>Cita.N_Cita = Ficha_Medica.N_Cita</sub> Ficha_Medica )

⋈<sub>Ficha_Medica.Rut_Veterinario = Veterinario.Rut_Veterinario</sub> Veterinario )

*La reunión con Veterinario usa el veterinario que firma la ficha (Ficha_Medica.Rut_Veterinario), no el de la cita.*

| **Mascota** | **Fecha_Hora** | **Diagnóstico** | **Tratamiento** | **Veterinario** |
|---|---|---|---|---|
| Max | 2026-10-10 10:00 | Dermatitis alérgica por pulgas | Antiparasitario externo y baño medicinal | Dra. Camila Rojas Fuentes |

#### Q2. Cliente y sus mascotas

**Proceso / RF / regla:** P1. Clientes y mascotas · RF-01, RF-02 · RN-01

**Pregunta:** ¿Qué mascotas tiene a su cargo el cliente 15.420.311-8 y cuál es su teléfono?

**Expresión:**

π<sub>Cliente.Rut_Cliente, Cliente.Nombre, Cliente.Telefono, Mascota.Nombre, Mascota.Especie</sub> (

σ<sub>Cliente.Rut_Cliente = '15.420.311-8'</sub>(Cliente) ⋈<sub>Cliente.Rut_Cliente = Mascota.Rut_Cliente</sub> Mascota )

| **Rut_Cliente** | **Cliente** | **Teléfono** | **Mascota** | **Especie** |
|---|---|---|---|---|
| 15.420.311-8 | Carlos Mendoza Silva | +56911223344 | Max | Canino |

#### Q3. Historial de responsables de una mascota

**Proceso / RF / regla:** P1. Clientes y mascotas · RF-02 · RN-02, RN-03

**Pregunta:** ¿Quiénes han sido responsables de Max y en qué período?

**Expresión:**

π<sub>Mascota.Nombre, Cliente.Nombre, Historial_Responsable.Fecha_Inicio, Historial_Responsable.Fecha_Fin</sub> (

( σ<sub>Historial_Responsable.ID_Mascota = 1</sub>(Historial_Responsable)

⋈<sub>Historial_Responsable.ID_Mascota = Mascota.ID_Mascota</sub> Mascota )

⋈<sub>Historial_Responsable.Rut_Cliente = Cliente.Rut_Cliente</sub> Cliente )

*Fecha_Fin nula indica el período vigente. Con los datos de prueba Max tuvo un solo responsable.*

| **Mascota** | **Responsable** | **Fecha_Inicio** | **Fecha_Fin** |
|---|---|---|---|
| Max | Carlos Mendoza Silva | 2021-04-15 | NULL (vigente) |

#### Q4. Citas de una fecha

**Proceso / RF / regla:** P2. Citas · RF-03 · RN-08

**Pregunta:** ¿Qué citas hay el 10/10/2026, de qué mascota y cliente, y con qué veterinario?

**Expresión:**

π<sub>Cita.N_Cita, Cita.Fecha_Hora, Cita.Estado, Mascota.Nombre, Cliente.Nombre, Veterinario.Nombre</sub> (

( ( σ<sub>Cita.Fecha_Hora ≥ '2026-10-10 00:00' ∧ Cita.Fecha_Hora < '2026-10-11 00:00'</sub>(Cita)

⋈<sub>Cita.ID_Mascota = Mascota.ID_Mascota</sub> Mascota )

⋈<sub>Mascota.Rut_Cliente = Cliente.Rut_Cliente</sub> Cliente )

⋈<sub>Cita.Rut_Veterinario = Veterinario.Rut_Veterinario</sub> Veterinario )

| **N_Cita** | **Fecha_Hora** | **Estado** | **Mascota** | **Cliente** | **Veterinario** |
|---|---|---|---|---|---|
| 1 | 2026-10-10 10:00 | atendida | Max | Carlos Mendoza Silva | Dra. Camila Rojas Fuentes |
| 2 | 2026-10-10 11:30 | atendida | Luna | Valentina Silva Castro | Dra. Camila Rojas Fuentes |

#### Q5. Veterinarios disponibles en un bloque

**Proceso / RF / regla:** P2. Citas · RF-03 · RN-05

**Pregunta:** ¿Qué veterinarios están libres el 10/10/2026 a las 10:00?

**Expresión:**

π<sub>Rut_Veterinario</sub>(Veterinario)

− π<sub>Rut_Veterinario</sub>( σ<sub>Fecha_Hora = '2026-10-10 10:00' ∧ Estado ≠ 'cancelada' ∧ Estado ≠ 'ausente'</sub>(Cita) )

*La diferencia de conjuntos resta a los veterinarios con una cita activa en ese bloque. Es la misma condición que define Bloque_Activo.*

| **Rut_Veterinario libre** |
|---|
| 13.987.654-2 (Dra. Beatriz Soto Lagos) |
| 16.234.567-8 (Dr. Felipe Navarro Toro) |

#### Q6. Atenciones firmadas por un veterinario

**Proceso / RF / regla:** P3. Atención clínica · RF-04, RF-05 · RN-12

**Pregunta:** ¿Qué fichas firmó la Dra. Camila Rojas (14.890.123-4) y de qué mascotas?

**Expresión:**

π<sub>Ficha_Medica.Fecha_Registro, Mascota.Nombre, Ficha_Medica.Diagnostico, Ficha_Medica.Tratamiento</sub> (

( σ<sub>Ficha_Medica.Rut_Veterinario = '14.890.123-4'</sub>(Ficha_Medica) ⋈<sub>Ficha_Medica.N_Cita = Cita.N_Cita</sub> Cita )

⋈<sub>Cita.ID_Mascota = Mascota.ID_Mascota</sub> Mascota )

| **Fecha_Registro** | **Mascota** | **Diagnóstico** | **Tratamiento** |
|---|---|---|---|
| 2026-10-10 | Max | Dermatitis alérgica por pulgas | Antiparasitario externo y baño medicinal |
| 2026-10-10 | Luna | Control sano y calendario de inmunización | Vacuna y desparasitación interna |

#### Q7. Productos con stock bajo o próximos a vencer

**Proceso / RF / regla:** P4. Inventario y abastecimiento · RF-06 · RN-10, RN-11

**Pregunta:** ¿Qué productos tienen 20 unidades o menos o vencen dentro de 60 días (consulta hecha el 10/10/2026, es decir, hasta el 09/12/2026)?

**Expresión:**

π<sub>ID_Producto, Nombre_Producto, Stock, Fecha_Vencimiento</sub> (

σ<sub>Stock ≤ 20 ∨ Fecha_Vencimiento ≤ '2026-12-09'</sub>(Producto) )

*Los umbrales (20 unidades y 60 días) son los mismos de la vista v_stock_critico de la Solemne 2. Bravecto aparece por vencimiento y el shampoo por stock y por estar vencido. Se controla un vencimiento por producto (RN-11).*

| **ID_Producto** | **Producto** | **Stock** | **Fecha_Vencimiento** |
|---|---|---|---|
| 1 | Antiparasitario Bravecto 20-40kg | 25 | 2026-11-30 |
| 3 | Shampoo Antialérgico Clorhexidina 250ml | 15 | 2026-08-20 |

#### Q8. Abastecimiento por proveedor

**Proceso / RF / regla:** P4. Inventario y abastecimiento · RF-08 · RN-15

**Pregunta:** ¿Qué entradas de inventario se registraron, de qué producto y de qué proveedor?

**Expresión:**

π<sub>Proveedor.Nombre_Proveedor, Producto.Nombre_Producto, Inventario.Cantidad, Inventario.Fecha_Movimiento</sub> (

( σ<sub>Inventario.Tipo_Movimiento = 'entrada'</sub>(Inventario) ⋈<sub>Inventario.ID_Producto = Producto.ID_Producto</sub> Producto )

⋈<sub>Inventario.Rut_Proveedor = Proveedor.Rut_Proveedor</sub> Proveedor )

*La salida del 10/10/2026 no aparece: no es una entrada y no tiene proveedor.*

| **Proveedor** | **Producto** | **Cantidad** | **Fecha_Movimiento** |
|---|---|---|---|
| Distribuidora FarmaVet SpA | Antiparasitario Bravecto 20-40kg | 30 | 2026-10-01 09:30 |
| Nutrición Animal Pro Ltda. | Alimento Premium Adulto 15kg | 50 | 2026-10-02 11:00 |

#### Q9. Ventas de un período con sus productos

**Proceso / RF / regla:** P5. Ventas y pagos · RF-07 · RN-13

**Pregunta:** ¿Qué productos se vendieron en octubre de 2026, en qué cantidad y con qué subtotal y total de venta?

**Expresión:**

π<sub>Venta.ID_Venta, Venta.Fecha_Pago, Producto.Nombre_Producto, Detalle_Venta.Cantidad, Detalle_Venta.Subtotal, Venta.Monto_Venta</sub> (

( σ<sub>Venta.Fecha_Pago ≥ '2026-10-01' ∧ Venta.Fecha_Pago ≤ '2026-10-31'</sub>(Venta)

⋈<sub>Venta.ID_Venta = Detalle_Venta.ID_Venta</sub> Detalle_Venta )

⋈<sub>Detalle_Venta.ID_Producto = Producto.ID_Producto</sub> Producto )

*Monto_Venta incluye también las prestaciones de la venta; por eso es mayor que el subtotal del producto.*

| **ID_Venta** | **Fecha_Pago** | **Producto** | **Cant.** | **Subtotal** | **Monto_Venta** |
|---|---|---|---|---|---|
| 1 | 2026-10-10 | Antiparasitario Bravecto 20-40kg | 1 | 32.000 | 52.000 |
| 2 | 2026-10-10 | Shampoo Antialérgico Clorhexidina 250ml | 1 | 12.500 | 30.500 |
| 3 | 2026-10-11 | Alimento Premium Adulto 15kg | 1 | 48.990 | 93.990 |

#### Q10. Conciliación del monto de cada venta

**Proceso / RF / regla:** P5. Ventas y pagos · RF-07 · RN-13

**Pregunta:** ¿Hay ventas cuyo Monto_Venta no coincide con la suma de sus líneas de productos y prestaciones?

**Expresión:**

TP ← ρ<sub>TP(ID_Venta, SP)</sub>( <sub>ID_Venta</sub>γ<sub>SUM(Subtotal)</sub>(Detalle_Venta) )

TS ← ρ<sub>TS(ID_Venta, SS)</sub>( <sub>ID_Venta</sub>γ<sub>SUM(Subtotal)</sub>(Detalle_Prestacion) )

π<sub>Venta.ID_Venta, Venta.Monto_Venta, TP.SP, TS.SS</sub> ( σ<sub>Venta.Monto_Venta ≠ TP.SP + TS.SS</sub> (

( Venta ⋈<sub>Venta.ID_Venta = TP.ID_Venta</sub> TP ) ⋈<sub>Venta.ID_Venta = TS.ID_Venta</sub> TS ) )

*Resultado esperado: vacío. Con los datos de prueba toda venta tiene líneas de ambos tipos; para ventas con un solo tipo se usa la reunión externa izquierda (⟕) y se toma 0 como suma faltante.*

| **Resultado** |
|---|
| Relación vacía: las tres ventas cuadran (52.000 = 32.000 + 20.000; 30.500 = 12.500 + 18.000; 93.990 = 48.990 + 45.000). |

#### Q11. Catálogo único de precios

**Proceso / RF / regla:** P6. Administración · RF-09 · RN-14

**Pregunta:** ¿Cuál es el precio vigente de cada producto y prestación, en una sola lista?

**Expresión:**

ρ<sub>(Tipo, Codigo, Nombre, Precio)</sub>( π<sub>'Producto', ID_Producto, Nombre_Producto, Precio_Unitario</sub>(Producto) )

∪ ρ<sub>(Tipo, Codigo, Nombre, Precio)</sub>( π<sub>'Prestacion', ID_Prestacion, Nombre_Prestacion, Precio</sub>(Prestacion) )

*La unión exige relaciones compatibles: ρ renombra los atributos y la proyección extendida agrega la constante Tipo.*

| **Tipo** | **Código** | **Nombre** | **Precio** |
|---|---|---|---|
| Producto | 1 | Antiparasitario Bravecto 20-40kg | 32.000 |
| Producto | 2 | Alimento Premium Adulto 15kg | 48.990 |
| Producto | 3 | Shampoo Antialérgico Clorhexidina 250ml | 12.500 |
| Prestacion | 1 | Consulta Médica General | 20.000 |
| Prestacion | 2 | Vacunación Séxtuple Canina | 18.000 |
| Prestacion | 3 | Profilaxis Dental Canina | 45.000 |

#### Q12. Ingresos por prestación

**Proceso / RF / regla:** P6. Administración · RF-07, RF-10 · RN-14

**Pregunta:** ¿Cuánto ingresó cada prestación clínica, ordenado de mayor a menor?

**Expresión:**

τ<sub>Ingresos ↓</sub> ( <sub>Prestacion.ID_Prestacion, Prestacion.Nombre_Prestacion</sub>γ<sub>SUM(Detalle_Prestacion.Subtotal) → Ingresos</sub> (

Detalle_Prestacion ⋈<sub>Detalle_Prestacion.ID_Prestacion = Prestacion.ID_Prestacion</sub> Prestacion ) )

*Se suman los subtotales cobrados (Precio_Aplicado), no el precio vigente, para no alterar la historia si el precio cambia.*

| **ID_Prestacion** | **Prestación** | **Ingresos** |
|---|---|---|
| 3 | Profilaxis Dental Canina | 45.000 |
| 1 | Consulta Médica General | 20.000 |
| 2 | Vacunación Séxtuple Canina | 18.000 |

#### Q13. Historial de compras de un cliente

**Proceso / RF / regla:** P5. Ventas y pagos · RF-01, RF-07 · RN-13

**Pregunta:** ¿Qué compras ha realizado el cliente 15.420.311-8, con su fecha, monto y forma de pago?

**Expresión:**

π<sub>Cliente.Nombre, Venta.ID_Venta, Venta.Fecha_Pago, Venta.Monto_Venta, Venta.Forma_Pago</sub> (

σ<sub>Cliente.Rut_Cliente = '15.420.311-8'</sub>(Cliente) ⋈<sub>Cliente.Rut_Cliente = Venta.Rut_Cliente</sub> Venta )

*Las ventas sin cliente (Venta.Rut_Cliente nulo, ON DELETE SET NULL) no participan en la reunión.*

| **Cliente** | **ID_Venta** | **Fecha_Pago** | **Monto_Venta** | **Forma_Pago** |
|---|---|---|---|---|
| Carlos Mendoza Silva | 1 | 2026-10-10 | 52.000 | Tarjeta Débito |
