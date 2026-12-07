> Fuente: Solemne 1 corregida (Parte I del compendio de la Solemne 3).

## Anexo A. Integración con SuperTienda

El CVTM forma parte de SuperTienda, que tiene sus propios sistemas de contabilidad, facturación, catálogo y compras. Este anexo define el **contrato de integración**: qué entidad se intercambia, quién es dueño del dato, con qué clave se identifica, en qué dirección viaja, con qué permiso, cada cuánto y cómo se valida. Los otros sistemas nunca leen ni escriben tablas directamente: leen vistas con un usuario de solo lectura (usr_integra01, rol rol_integracion_lectura), definidas en el script de seguridad de la Solemne 2.

**TABLA 30.** CONTRATO DE INTEGRACIÓN CON SUPERTIENDA

| **Entidad o vista** | **Dueño del dato** | **Clave** | **Dirección** | **Permiso** | **Frecuencia** | **Validación** |
|---|---|---|---|---|---|---|
| v_venta_resumen (Venta + Detalle_Venta + Detalle_Prestacion) | CVTM (Cajero registra; Administrador responde) | ID_Venta | CVTM → Contabilidad / ERP | SELECT sobre la vista para rol_integracion_lectura | Diaria, después del cierre de caja | Diferencia = 0 en todas las filas (misma regla que Q10); número de ventas igual al del cierre |
| mv_ingresos_mensuales (vista materializada emulada) | CVTM (Administrador) | (Periodo, Forma_Pago) | CVTM → Contabilidad | SELECT sobre veterinaria_dw.mv_ingresos_mensuales | Se refresca cada día a las 02:00 (evento ev_refrescar_mv_ingresos); se lee una vez al mes | Ingreso_Total del período = suma de Monto_Venta del mes en v_venta_resumen |
| v_stock_critico (Producto) | CVTM (Encargado de tienda) | ID_Producto | CVTM → Catálogo y stock de SuperTienda | SELECT sobre la vista | Al inicio de cada jornada | Stock ≤ 20 o vencimiento dentro de 60 días (filtro de la vista); el ID_Producto existe en el catálogo de SuperTienda |
| Ventas para facturación (Venta y detalles) | CVTM (Cajero) | ID_Venta | CVTM → Facturación electrónica | Servicio de la aplicación con lectura; la base no emite documentos | Por cada venta confirmada | Monto facturado = Monto_Venta; una sola factura por ID_Venta |
| Entregas de proveedores (Inventario, tipo 'entrada') | Compras de SuperTienda (pedido); CVTM (recepción) | (Rut_Proveedor, ID_Producto, Fecha_Movimiento) | SuperTienda → CVTM | INSERT en Inventario solo para rol_encargado_tienda; el proveedor no accede | En cada recepción | Proveedor existe; Cantidad > 0; Tipo_Movimiento = 'entrada'; stock actualizado en la misma transacción |

Campos que publica la vista de ventas:

**TABLA 31.** CONTRATO DE DATOS DE V_VENTA_RESUMEN

| **Campo** | **Tipo** | **Descripción** |
|---|---|---|
| ID_Venta | INT | Identificador estable de la venta; el otro sistema lo guarda para no duplicar al releer. |
| Fecha_Pago | DATE | Fecha en que se pagó. |
| Forma_Pago | VARCHAR(20) | Efectivo, tarjeta o transferencia. |
| Monto_Venta | DECIMAL(10,2) | Total pagado. |
| Total_Productos | DECIMAL(10,2) | Suma de Detalle_Venta.Subtotal. |
| Total_Prestaciones | DECIMAL(10,2) | Suma de Detalle_Prestacion.Subtotal. |
| Diferencia | DECIMAL(10,2) | Monto_Venta − Total_Productos − Total_Prestaciones; debe ser 0. |

Reglas de la integración:

- **Mínimo privilegio:** usr_integra01 solo tiene SELECT sobre las dos vistas y la vista materializada; no ve tablas.

- **Sin datos personales ni clínicos:** las vistas no incluyen RUT, correo, teléfono, diagnósticos ni tratamientos (RNF-05).

- **Idempotencia:** cada registro se identifica por su clave (ID_Venta, ID_Producto); releer no duplica.

- **Desfase conocido:** mv_ingresos_mensuales puede tener hasta un día de atraso; lo que se necesita al instante se lee de las vistas.

- **Trazabilidad:** cada sistema usa su propia cuenta, por lo que se puede auditar quién leyó qué.

## Anexo B. Bitácora unificada del proyecto

La bitácora reúne en una sola tabla las decisiones de la Solemne 1, de la Solemne 2 y de esta consolidación, con fecha en formato dd/mm/aaaa, responsable, decisión, resultado, evidencia y sección del informe donde quedó el cambio. La bitácora de la Solemne 2 no registró fechas por actividad; esas filas se identifican por período.

**TABLA 32.** BITÁCORA DE DECISIONES

| **Fecha** | **Responsable** | **Decisión** | **Resultado** | **Evidencia** | **Sección** |
|---|---|---|---|---|---|
| 08/08/2026 | Equipo completo | Desarrollar el proyecto por etapas y usar formato IEEE. | Estrategia de trabajo progresiva e informe formal. | Estructura del informe | I |
| 10/08/2026 | Equipo completo | Modelar un centro veterinario con tienda de mascotas. | Dominio del proyecto definido. | Sección II.A | II |
| 10–16/08/2026 | Equipo completo | Dividir el trabajo en requerimientos, procesos, reglas, actores, datos, consultas, metadatos y niveles de modelamiento, tras la primera revisión (48/100). | Secciones del informe asignadas. | Tabla de responsabilidades (Anexo C) | III, IV |
| 16/08/2026 | Equipo completo | Separar los niveles conceptual, lógico y físico e incorporar metadatos. | Informe organizado por niveles; sección de metadatos. | Secciones IV.F, V y VI | IV–VI |
| 21/08/2026 | Nicolás, Benjamín | Usar el modelo ER/UML como base del esquema relacional. | Correspondencia entre modelo conceptual y lógico. | Figs. 2–4 | V, VI |
| 21/08/2026 | Eydan, Bastian | Registrar decisiones en una bitácora y documentar los cambios entre versiones, con el historial del chat del grupo como respaldo. | Bitácora como registro permanente. | Este anexo | Anexo B |
| 23/08/2026 | Equipo completo | Consolidar la información clínica en Ficha_Medica y usar una tabla consolidada como referencia del modelo. | Nomenclatura clínica única. | Tabla de metadatos | IV.F |
| 24/08/2026 | Eydan | Incluir responsables y participación en la bitácora. | Bitácora con aportes individuales. | Este anexo | Anexo B |
| 28–29/08/2026 | Equipo completo | Reorganizar el trabajo por problemas con las fechas y la retroalimentación en Blackboard. | Plan ajustado a las nuevas fechas. | — | — |
| 05–06/09/2026 | Equipo completo | Revisión integral técnica y formal antes de la entrega. | Lista de correcciones. | — | Todo |
| 07/09/2026 | Nicolás | Clasificar entidades fuertes y débiles. | Clasificación incluida en el ER. | Tabla de clasificación de entidades | VI.A |
| 07/09/2026 | Benjamín | Estandarizar nombres de PK, FK y atributos y corregir los atributos de Venta. | Venta con Fecha_Pago, Monto_Venta y Forma_Pago; nombres consistentes. | Metadatos y esquema | IV.F, VI.D |
| 07/09/2026 | Bastian, Benjamín | Trasladar el DDL a un anexo y revisar el SQL. | DDL separado del modelo; tipos consistentes. | DDL de la Solemne 2 | — |
| 07/09/2026 | Eydan | Completar el anexo de LLM, bibliografía y revisión editorial. | Entrega de la Solemne 1 (nota 4,0). | Anexo D, Referencias | Anexo D |
| Período S2 | Equipo completo | Incorporar Historial_Responsable, la columna generada Bloque_Activo y los estados pendiente/confirmada/atendida/cancelada/ausente; eliminar Cita_Prestacion; redefinir RF-08 a RF-10; DDL como fuente de verdad. | Modelo de 14 tablas y 16 FK. | DDL 01_crear_tablas.sql (S2) | IV, VI |
| Período S2 | Nicolás | Desarrollar los 14 casos de uso extendidos, actualizar las figuras de clases y ER y la matriz Actor × Tabla. | Fichas UC1–UC14 y matriz de acceso. | Sección V de la S2 | V, IV.H |
| Período S2 | Benjamín | Actualizar el modelo relacional a 14 tablas, normalizar y unificar el diccionario con el DDL. | Modelo físico consistente. | Sección VI de la S2 | VI |
| Período S2 | Neil | Adaptar los datos de prueba (42 filas), alinear las 10 consultas y redactar el álgebra. | Datos y consultas verificables. | Scripts 04 y 06 (S2) | VII |
| Período S2 | Eydan | Pruebas P1–P29, transacciones, concurrencia, índices y bitácora. | Pruebas de restricciones y de rendimiento. | Sección X de la S2 | II.D |
| Período S2 | Bastian | SQL avanzado, seguridad, respaldos y anexo de integración con SuperTienda. | Vistas, roles y contrato de integración. | Script 07_seguridad.sql (S2) | Anexo A |
| 06/12/2026 | Benjamín (con apoyo de Claude) | Corregir la Solemne 1 con los comentarios del profesor y alinearla con la Solemne 2: fichas extendidas, Crow's Foot con cardinalidades, 3FN, álgebra por proceso, integración, actor Cajero unificado, Historial_Responsable como entidad fuerte con dependencia de existencia. | Solemne 1 corregida. | Este documento; repositorio con diagramas y script de verificación | Todo |
| 06/12/2026 | Benjamín (con apoyo de Claude) | Verificar las 13 consultas de álgebra con los 42 datos de prueba de la S2 y alinear consultas, umbrales y vistas con la S2. | 13 resultados correctos; Q10 vacía; colisión de horario rechazada. | verificacion/verificar_algebra.py | VII |

## Anexo C. Distribución de responsabilidades

**TABLA 33.** RESPONSABILIDADES POR INTEGRANTE

| **Integrante** | **Solemne 1** | **Solemne 2** | **Evidencia** |
|---|---|---|---|
| Bastian Aguilar | Revisión general y correcciones acumulativas; traslado del DDL a anexo. | SQL avanzado, seguridad, respaldos, integración con SuperTienda e integración final. | Anexo A; script 07 de la S2 |
| Nicolás Cifuentes | Modelo conceptual ER/UML y clasificación de entidades. | Casos de uso extendidos, figuras de clases y ER, matriz Actor × Tabla e integración del documento. | Sección V; Figs. 1–3 |
| Benjamín González | Esquema relacional, claves y nomenclatura; corrección de Venta. | Modelo relacional de 14 tablas, normalización, diccionario y DDL. Consolidación de esta corrección. | Sección VI; Fig. 4; este documento |
| Neil Osorio | Dominio y negocio veterinario. | Datos de prueba, consultas SQL y álgebra relacional. | Secciones II y VII |
| Eydan Seguel | Consolidación del documento, bitácora y anexo de LLM. | Pruebas, transacciones, concurrencia, índices, bitácora y declaración de IA. | Anexos B y D |

## Anexo D. Declaración de uso de modelos de lenguaje (LLM)

Las respuestas de los LLM se consideraron propuestas y no evidencia. Para cada uso se indica la herramienta, el propósito, el prompt, la respuesta, la verificación humana y qué cambios se aceptaron o rechazaron.

### A. Usos durante la Solemne 1

**TABLA 34.** USO DE LLM EN LA SOLEMNE 1

| **Uso** | **Herramienta** | **Prompt (síntesis)** | **Respuesta** | **Verificación humana** | **Aceptado** | **Rechazado o ajustado** |
|---|---|---|---|---|---|---|
| Clase 1: diagnóstico y conceptos | Gemini 3.1 Pro | Problemas operativos y de seguridad de una clínica y tienda que usa solo Excel; ejemplos de dato, información y conocimiento. | Lista genérica de problemas y ejemplos. | El equipo validó que los problemas aplicaran a una operación dual clínica-tienda. | Problemas de concurrencia de inventario y de tipado. | Problemas genéricos no aplicables; se reescribió el ejemplo de conocimiento (consultas dermatológicas en verano). |
| Clase 2: requerimientos, reglas y metadatos | Gemini 3.1 Pro | Evaluar el avance en PDF frente a la rúbrica; analizar metadatos y reglas. | Estructura por niveles conceptual, lógico y físico; ejemplos de reglas. | Contraste con la pauta y con las necesidades del CVTM. | Estructura por niveles; tipos SQL en metadatos. | Ejemplos genéricos de reglas: el equipo redactó reglas propias. |
| Clase 3: modelo conceptual | Gemini 3.1 Pro | Revisar el ER y el borrador; validar FK y entregables. | Unificar el nivel conceptual duplicado, reordenar el nivel lógico, recordar el anexo de integración. | Se verificó que Detalle_Venta resolviera la relación N:M y que no cambiaran las reglas. | Unificación y reordenamiento. | El anexo de integración no se incorporó en esa versión; se agrega en esta corrección (Anexo A). |
| Clase 4: entrega final | Gemini 3.1 Pro | Redactar correcciones para entidades fuertes/débiles, atributos cruzados, tablas duplicadas y DDL mal ubicado. | Textos de entidades, nomenclatura Ficha_Medica, PK/FK corregidas, DDL a anexo, referencias IEEE. | Cada bloque se contrastó con los diagramas del grupo; reemplazos aplicados a mano. | Todos los textos, tras la revisión. | No se registraron propuestas rechazadas. |
| Bitácora | ChatGPT (GPT-5.6 Luna) | Construir una bitácora académica de decisiones (fecha, decisión, motivo, responsable, resultado) sin inventar datos. | Tabla cronológica de decisiones. | Los integrantes revisaron que cada decisión correspondiera a lo conversado. | Orden cronológico y columnas. | Se separaron decisiones grupales de responsabilidades individuales. |

### B. Usos durante la Solemne 2

En la Solemne 2 se usaron Claude Sonnet 5.5 (Nicolás: casos de uso, matriz Actor × Tabla y figuras), ChatGPT (Eydan: errores SQL, pruebas P1–P26, transacciones, MVCC e índices) y otras herramientas declaradas por Benjamín. Los prompts completos, respuestas y validaciones están en la sección XVI de ese informe. Entre los errores detectados por el equipo figuran que la herramienta afirmó que no existía el actor Cajero y que el informe no tenía contenido; ambos se corrigieron al revisar.

### C. Uso en esta consolidación

**TABLA 35.** USO DE LLM EN LA CONSOLIDACIÓN

| **Campo** | **Detalle** |
|---|---|
| Fecha | 06/12/2026 |
| Herramienta y modelo | Claude Code (Anthropic), modelo Claude Opus 5.5 |
| Archivos entregados | Informe de la Solemne 1 con los comentarios del profesor, informe de la Solemne 2 con sus comentarios, pautas de las Solemnes 1, 2 y 3. |
| Contexto y prompt | «Necesito que arregles toda la solemne 1, no importa la cantidad de páginas que salgan. Hazlo perfecto, básate en la solemne 2 para realizar cosas. Corrige y prioriza comentarios. […] Necesito que cumpla todos los requisitos que mencioné y que al mismo tiempo sea coherente con la solemne 2. Además quiero que corrijas la solemne 1 con los comentarios que el profesor puso. […] Básate en la segunda solemne para nombres, variables, etc. ya que es la solemne con mayor nota.» (se adjuntaron las pautas de las tres solemnes). |
| Respuesta | Mapeo de los 30 comentarios de la Solemne 1 y de los comentarios aplicables de la Solemne 2; redacción de este documento; cuatro diagramas regenerados (casos de uso, clases, ER y Crow's Foot); script que ejecuta en SQLite la traducción SQL de las 13 consultas de álgebra sobre los 42 datos de prueba. |
| Verificación automática | Las 13 consultas devolvieron los resultados de la sección VII; Q10 devolvió vacío; una segunda cita activa a la misma hora fue rechazada por UNIQUE; la reunión natural Mascota ⋈ Cliente devolvió 0 filas, lo que justifica usar reuniones theta. |
| Verificación humana requerida antes de entregar | 1) Contrastar nombres, tipos y nulidad de la Tabla de metadatos con 01_crear_tablas.sql. 2) Revisar que las figuras coincidan con el modelo. 3) Ejecutar verificar_algebra.py. 4) Confirmar las decisiones propuestas de la fila siguiente. 5) Completar las fechas de la Solemne 2 en la bitácora. |
| Decisiones propuestas por la herramienta (a aceptar o rechazar por el equipo) | Actor único Cajero y rol rol_cajero; Historial_Responsable como entidad fuerte con dependencia de existencia; retiro de la regla del proveedor con órdenes pendientes (reemplazada por RN-16); vencimiento por producto; llave alternativa propuesta (ID_Mascota, Fecha_Inicio). |

## Anexo E. Trazabilidad de las correcciones

Cada comentario del profesor en la Solemne 1 (C0–C29) y los comentarios de la Solemne 2 que afectan secciones compartidas se asocian con la corrección aplicada y la sección donde quedó.

**TABLA 36.** COMENTARIOS DEL PROFESOR Y SU CORRECCIÓN

| **Comentario** | **Observación** | **Corrección** | **Sección** |
|---|---|---|---|
| C0, C18 | La introducción prometía productos ausentes. | Alcance alineado con lo entregado; 3FN, álgebra e integración agregados. | I.B, VI.G, VII, Anexo A |
| C1 | Mantener cada RF hasta el modelo y una consulta. | Columnas Proceso, UC y Tablas en RF; consultas Q por proceso. | III.A, IV.B, VII |
| C2 | Ficha extendida y pregunta de álgebra por proceso. | 14 fichas; 13 consultas, al menos una por proceso. | V.B, VII.B |
| C3, C13, C26 | Modelar el cambio de responsable. | Historial_Responsable con Fecha_Inicio y Fecha_Fin. | IV.C, V.C, VI.A, VI.G |
| C4, C15 | Faltaban fichas de casos de uso. | Ficha por caso con precondición, flujos, términos y postcondición. | V.B |
| C5, C14, C27 | Crow's Foot con PK, SK, FK y cardinalidades. | Fig. 4, esquema con AK y tabla de mín/máx. | VI.C–VI.F |
| C6 | Verificación humana y cambios aceptados o rechazados. | Columnas de verificación, aceptado y rechazado. | Anexo D |
| C7, C17 | Bitácora con fechas, decisión, resultado y respaldo. | Bitácora unificada con evidencia y sección. | Anexo B |
| C8, C20 | Conectar cada problema con un requisito, regla y prueba. | Casos concretos y tabla problema → prueba. | II.B, II.D |
| C9, C22 | Mismos nombres de actores en todo el informe. | Actores unificados (Cajero). | IV.A, V.A, IV.H |
| C10 | Criterios de aceptación y trazabilidad. | Criterio por RF; promociones retiradas. | III.A |
| C11 | Historia de responsables y regla de vigencia. | RN-02 y RN-03. | IV.C |
| C12 | Tipos, claves y nulidad iguales al esquema final. | Metadatos alineados con el DDL. | IV.F |
| C16 | Revisar multiplicidades y nombres iguales al ER. | Tabla de multiplicidades; mismos nombres en clases, ER y Crow's Foot. | V.C, VI.A |
| C19 | Mismo enfoque con ejemplos en metadatos e indicadores. | Dominios con ejemplos e indicadores con casos del CVTM. | IV.F, II.E |
| C21 | Beneficios como condiciones verificables. | Tabla de indicadores con meta. | II.E |
| C23 | Qué entidad y atributo almacena cada dato. | Tabla dato → Tabla.Atributo. | IV.D |
| C24 | Álgebra por proceso con relaciones existentes. | Q1–Q13 solo con tablas y atributos del DDL. | VII |
| C25 | Quién lee o modifica cada dato sensible. | Matriz de acceso y tabla de datos sensibles. | IV.H |
| C28 | Dependencias, llave y descomposición. | Normalización desde la planilla hasta 3FN y FNBC. | VI.G |
| C29 | Contrato real de integración. | Contrato con los siete campos pedidos. | Anexo A |
| S2: C5001, C5002 | Problema concreto y cambios; diagnóstico con casos. | I.A, I.C y casos D1–D8. | I, II.B |
| S2: C5005, C5006, C5007 | Ventajas medibles; criterio por RF; meta por RNF. | Indicadores, criterios y metas. | II.E, III |
| S2: C5008, C5062 | Un nombre por actor. | Cajero único; nota sobre rol_cajero. | IV.A |
| S2: C5012–C5015 | Reuniones con condición explícita. | Solo reuniones theta; contraejemplo de reunión natural. | VII.A |
| S2: C5016 | Vencimiento por producto, no por lote. | RN-11. | IV.C |
| S2: C5022 | Crow's Foot en la sección del modelo relacional. | Fig. 4 en VI.C. | VI.C |
| S2: C5023 | Dirección de «extend» y líneas faltantes. | «extend» de UC7 a UC5; Veterinario–UC7 y Encargado–UC14. | V.A |
| S2: C5028 | Clases de asociación. | Detalle_Venta y Detalle_Prestacion como clases de asociación. | V.C |
| S2: C5029–C5031 | Clasificación única de entidades y doble línea. | Fuertes/débiles unificadas; participación total con línea doble. | VI.A |
| S2: C5035, C5036 | Cita en 3FN; justificar Monto_Venta. | Bloque_Activo solo físico; Monto_Venta justificado y conciliado. | VI.G.6 |
| S2: C5046, C5052 | Numeración única; sin notas internas. | Tablas y figuras correlativas; texto limpio. | Todo |
| S2: C5068, C5069 | Fechas, evidencia y sección por cambio. | Columnas Evidencia y Sección. | Anexo B |
| S2: C5071 | Prompts con contexto. | Prompt completo con archivos y objetivo. | Anexo D.C |

## Referencias

[1] TELEDUC, «Excel vs MySQL: ¿cuál es el mejor para tus datos?», TELEDUC – Educación a Distancia, 2025.

[2] J. E. Arias Pérez, «Data, information, knowledge and its productivity in companies of the public sector of Medellín», *Scielo*, vol. 14, n.º 28, 2011.

[3] A. Jonker y A. Gomstyn, «¿Qué es la gestión de requisitos?», IBM. [En línea].

[4] Oracle, «¿Qué es una base de datos relacional?», 18 de junio de 2021. [En línea]. Disponible: https://www.oracle.com/latam/database/what-is-a-relational-database/

[5] R. Elmasri y S. B. Navathe, *Fundamentals of Database Systems*, 7.ª ed. Hoboken, NJ, EE. UU.: Pearson, 2016.

[6] A. Silberschatz, H. F. Korth y S. Sudarshan, *Database System Concepts*, 7.ª ed. Nueva York, EE. UU.: McGraw-Hill, 2020.

[7] Oracle Corporation, *MySQL 8.0 Reference Manual*. [En línea]. Disponible: https://dev.mysql.com/doc/refman/8.0/en/
