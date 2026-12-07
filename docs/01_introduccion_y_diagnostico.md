> Fuente: Solemne 1 corregida (Parte I del compendio de la Solemne 3).

*Universidad San Sebastián · Facultad de Ingeniería · ICIF F004 Bases de Datos*

# Diseño y modelamiento de un SGBD para un Centro Veterinario y Tienda de Mascotas (CVTM)

**Solemne 1 corregida: del negocio al modelo relacional normalizado y al álgebra relacional**

*Versión consolidada, coherente con la Solemne 2 (base veterinaria_db, MySQL 8.0)*

| **Integrante** | **Afiliación** | **Correo** |
|---|---|---|
| Bastian Aguilar Araya | Facultad de Ingeniería, Universidad San Sebastián, Bellavista, Chile | baguilara2@correo.uss.cl |
| Nicolás Cifuentes Westhoff | Facultad de Ingeniería, Universidad San Sebastián, Bellavista, Chile | ncifuentesw@correo.uss.cl |
| Benjamín González | Facultad de Ingeniería, Universidad San Sebastián, Bellavista, Chile | bgonzalezc10@correo.uss.cl |
| Neil Osorio Morán | Facultad de Ingeniería, Universidad San Sebastián, Bellavista, Chile | nosoriom@correo.uss.cl |
| Eydan Seguel Pérez | Facultad de Ingeniería, Universidad San Sebastián, Bellavista, Chile | eseguelp1@correo.uss.cl |

**Resumen—** Este informe presenta la versión corregida de la Solemne 1 del proyecto CVTM. Parte de la descripción del negocio y del diagnóstico del manejo actual en planillas, define 10 requerimientos funcionales con criterio de aceptación y 5 no funcionales con meta medible, identifica seis actores y seis procesos, y formaliza 16 reglas de negocio indicando si se aplican en el DDL o en la capa de lógica. Con esa base se construyen los 14 casos de uso extendidos, el diagrama de clases UML, el modelo entidad-relación con entidades fuertes y débiles y el modelo relacional Crow's Foot de 14 tablas con llaves primarias, alternativas y foráneas y cardinalidades mínimas y máximas. El esquema se normaliza desde la planilla original hasta la tercera forma normal mostrando las dependencias funcionales, y cada proceso se respalda con al menos una consulta de álgebra relacional cuyo resultado se verificó sobre los datos de prueba de la Solemne 2. Se agregan el anexo de integración con SuperTienda, la bitácora unificada y la declaración de uso de LLM.

**Palabras clave—** SGBD, modelo entidad-relación, Crow's Foot, normalización, 3FN, álgebra relacional, casos de uso, centro veterinario.

## I. Introducción

### A. Problema

El Centro Veterinario y Tienda de Mascotas (CVTM) atiende pacientes (consultas, vacunaciones y procedimientos) y vende alimentos, medicamentos y accesorios. Hoy registra todo en fichas de papel y en planillas Excel separadas por pestaña (agenda, fichas, ventas, stock). Esto produce cuatro fallas concretas que se describen en la sección II.B: RUT mal digitados que dejan citas sin responsable, clientes duplicados entre pestañas, stock que queda negativo cuando dos ventas ocurren al mismo tiempo y diagnósticos visibles para cualquier persona que abra el archivo. Además, cuando una mascota cambia de dueño se sobrescribe el RUT y se pierde quién era responsable en cada fecha. El objetivo es diseñar una base de datos relacional que impida estos errores por construcción y que responda las consultas del negocio.

### B. Alcance de este documento

Este documento cubre el recorrido **desde el negocio hasta el modelo relacional normalizado y el álgebra relacional**, que es lo que exige la Solemne 1. Todo lo que se anuncia aquí está desarrollado en el cuerpo del informe:

- **Sección II.** Descripción del negocio, diagnóstico con casos concretos, conceptos de dato, información y conocimiento, trazabilidad problema → solución y ventajas medibles del SGBD.

- **Sección III.** Requerimientos funcionales con criterio de aceptación y no funcionales con meta medible.

- **Sección IV.** Actores, procesos, reglas de negocio, datos, consultas, metadatos y arquitectura con matriz de acceso.

- **Sección V.** Modelo conceptual: diagrama de casos de uso, 14 fichas extendidas y diagrama de clases UML.

- **Sección VI.** Modelo lógico: modelo ER con entidades fuertes y débiles, modelo relacional Crow's Foot con llaves y cardinalidades, y normalización hasta 3FN.

- **Sección VII.** Álgebra relacional: al menos una consulta por proceso, con su resultado verificado.

- **Anexos.** Integración con SuperTienda, bitácora unificada, distribución de responsabilidades, declaración de uso de LLM y tabla de trazabilidad de las correcciones.

El nivel físico (script DDL, datos de prueba, transacciones, concurrencia, índices, seguridad y respaldos) se desarrolló en la Solemne 2 y no se repite. Aquí solo se usa como **fuente de verdad**: los nombres de tablas y atributos, los tipos de datos, la nulidad y las restricciones de este documento coinciden con el DDL de la base veterinaria_db (14 tablas, 14 llaves primarias, 16 llaves foráneas, 2 restricciones UNIQUE, 15 CHECK y 2 valores por defecto).

### C. Cambios respecto de la versión evaluada

La versión anterior obtuvo nota 4,0 porque la introducción prometía productos que no estaban en el documento. La tabla siguiente resume qué se agregó o corrigió y dónde quedó; el detalle por comentario del profesor está en el Anexo E.

**TABLA 1.** RESUMEN DE CAMBIOS RESPECTO DE LA VERSIÓN EVALUADA

| **Observación de la evaluación** | **Corrección aplicada** | **Sección** |
|---|---|---|
| Faltaban casos de uso extendidos | 14 fichas con actor, precondiciones, postcondiciones, flujo normal, término normal, flujos alternativos y término alternativo | V.B |
| Crow's Foot incompleto | Diagrama final de 14 tablas con PK, llaves alternativas (UQ), FK, tipos y cardinalidad mínima y máxima en ambos extremos de las 16 relaciones | VI.C–VI.E |
| Sin demostración de 3FN | Normalización desde la planilla original: dependencias funcionales, claves candidatas, 1FN, 2FN, 3FN y revisión BCNF | VI.G |
| Sin álgebra relacional | 13 consultas (al menos una por proceso) con operadores σ, π, ⋈θ, ∪, −, ρ y γ, y su resultado verificado | VII |
| Sin anexo de integración | Contrato de integración con SuperTienda: entidad, dueño, clave, dirección, permiso, frecuencia y validación | Anexo A |
| Cambio de responsable no modelado | Entidad Historial_Responsable con Fecha_Inicio y Fecha_Fin y regla de vigencia | IV.C, VI.A |
| Nombres de actores inconsistentes | Un solo nombre por actor en todo el documento (Cajero reemplaza a Vendedor/Cajero) | IV.A |
| Bitácora fragmentada | Bitácora unificada con fecha, decisión, resultado, evidencia y sección afectada | Anexo B |
| LLM sin verificación ni cambios | Declaración con prompt, respuesta, verificación y cambios aceptados o rechazados | Anexo D |

## II. Descripción del negocio y diagnóstico

### A. Descripción del negocio

El CVTM es un centro pequeño que combina dos líneas de negocio. La **clínica** agenda citas con veterinarios, registra la atención en una ficha médica (diagnóstico, tratamiento y observaciones) y cobra prestaciones como consulta general, vacunación o profilaxis dental. La **tienda** vende productos (alimentos, antiparasitarios, shampoos y accesorios) que se abastecen de proveedores externos y cuyo stock y vencimiento deben controlarse. Una misma venta puede incluir productos y prestaciones, y la cobra un cajero.

Los responsables de las mascotas (clientes) se identifican por su RUT. Cada mascota tiene un responsable vigente, pero puede cambiar de dueño a lo largo de su vida; el negocio necesita saber quién era responsable en cada fecha para atribuir citas y ventas correctamente.

**Fuera del alcance** de esta versión: hospitalización, recordatorios automáticos de vacunas pendientes, promociones y descuentos, órdenes de compra a proveedores y emisión de documentos tributarios. Estas funciones aparecían en la versión anterior y se retiraron en la Solemne 2 porque ninguna tabla las soportaba.

### B. Diagnóstico del manejo actual con casos del CVTM

Excel es una herramienta de análisis y no un motor de gestión de datos: carga el archivo completo en memoria, sus fórmulas dependen de la posición de las celdas y no ofrece transacciones ni control de concurrencia (propiedades ACID). Los escenarios siguientes son representativos de la operación diaria del CVTM y muestran cómo esas limitaciones se convierten en errores del negocio.

**TABLA 2.** PROBLEMAS DEL MANEJO ACTUAL CON CASOS DEL CVTM

| **N.º** | **Problema** | **Caso concreto en el CVTM** | **Consecuencia** |
|---|---|---|---|
| D1 | Falta de integridad referencial | Al agendar la cita de Max, la recepcionista digita el RUT 15.420.311-9 en vez de 15.420.311-8. | La cita queda asociada a un cliente que no existe; no se puede llamar para confirmar. |
| D2 | Duplicación de datos | Carlos Mendoza aparece en la pestaña Ventas con teléfono +56911223344 y en Fichas con otro número. | No se sabe cuál es el dato correcto; los reportes por cliente cuentan dos personas. |
| D3 | Sin control de concurrencia | Quedan 25 unidades de Bravecto; caja y bodega editan la planilla a la vez y ambas descuentan sobre el mismo valor. | El stock registrado no coincide con el físico o queda negativo. |
| D4 | Colisión de agenda | Dos personas agendan a la Dra. Camila Rojas el 10/10/2026 a las 10:00 en pestañas distintas. | Dos pacientes llegan al mismo bloque; uno debe esperar o reagendarse. |
| D5 | Pérdida de historia | Luna cambia de dueño y se sobrescribe el RUT en la planilla. | Las citas y ventas pasadas aparecen como del nuevo dueño. |
| D6 | Seguridad insuficiente | Cualquier persona que abre el archivo ve diagnósticos y datos de contacto. | Se expone información clínica y personal a personal no autorizado. |
| D7 | Vencimientos no controlados | El shampoo de clorhexidina vence el 20/08/2026 y nadie lo revisa. | Se vende o se pierde un producto vencido. |
| D8 | Totales inconsistentes | El total de la venta se escribe a mano y no coincide con la suma de sus líneas. | El cierre de caja no cuadra. |

### C. Dato, información y conocimiento

Para justificar la migración a un SGBD conviene distinguir tres niveles del procesamiento de datos [2]:

- **Dato:** valor aislado y sin contexto, como una celda suelta de la planilla. Ejemplo: la cadena «15000» o la fecha «12/03/2026». Por sí solo no responde ninguna pregunta del negocio.

- **Información:** datos relacionados en un contexto con sentido para la operación. Ejemplo clínico: «Max, mascota de Carlos Mendoza, fue atendido por dermatitis alérgica el 10/10/2026 por la Dra. Camila Rojas». Ejemplo comercial: «El 10/10/2026 se vendió 1 Bravecto a Carlos Mendoza por $32.000».

- **Conocimiento:** interpretación de grandes volúmenes de información para encontrar patrones que guían decisiones. Ejemplo: al analizar varios años de fichas, la administración concluye que las consultas dermatológicas de caninos aumentan en verano y compra antiparasitarios con anticipación.

En una planilla los datos existen, pero relacionarlos depende de que cada persona copie bien los valores. El SGBD garantiza las relaciones mediante llaves, de modo que la información se obtiene con una consulta y el conocimiento se apoya en datos confiables.

### D. Del problema a la solución

Cada problema del diagnóstico se conecta con el requerimiento que lo atiende, la regla de negocio que lo formaliza, el mecanismo que la hace cumplir y la prueba que lo demuestra. Las pruebas con código de error se ejecutaron en MySQL 8.0 en la Solemne 2; las consultas Q se verificaron para este informe (sección VII).

**TABLA 3.** TRAZABILIDAD PROBLEMA – REQUERIMIENTO – REGLA – MECANISMO – PRUEBA

| **Problema** | **RF / RNF** | **Regla** | **Mecanismo** | **Prueba** |
|---|---|---|---|---|
| D1 RUT inexistente | RF-01, RF-02, RNF-01 | RN-01 | FK Mascota.Rut_Cliente → Cliente (NOT NULL) | Insertar mascota con RUT inexistente: error 1452 |
| D2 Duplicación | RF-01, RNF-01 | RN-04 | PK Cliente.Rut_Cliente; un solo registro por cliente referenciado por FK | Insertar RUT repetido: error 1062 |
| D3 Concurrencia de stock | RF-06, RF-07, RNF-01 | RN-10, RN-13 | CHECK Stock ≥ 0; venta y descuento en una transacción con SELECT … FOR UPDATE | Actualizar Stock a un valor negativo: error 3819; venta fallida revertida con ROLLBACK |
| D4 Colisión de agenda | RF-03 | RN-05 | Columna generada Cita.Bloque_Activo + UNIQUE (Rut_Veterinario, Bloque_Activo) | Segunda cita activa a la misma hora: error 1062; Q5 |
| D5 Pérdida de historia | RF-02 | RN-02, RN-03 | Tabla Historial_Responsable con Fecha_Inicio y Fecha_Fin | Historial con mascota o cliente inexistente: 1452; Fecha_Fin < Fecha_Inicio: 3819; Q3 |
| D6 Seguridad | RF-10, RNF-02, RNF-05 | RN-12 | Roles del SGBD con mínimo privilegio (matriz de la sección IV.H) | Recepcionista lee diagnóstico: error 1142 |
| D7 Vencimientos | RF-06 | RN-11 | Producto.Fecha_Vencimiento y consulta de alerta | Q7 devuelve los productos por vencer |
| D8 Totales | RF-07, RNF-01 | RN-13 | Monto_Venta guardado al cerrar la venta y conciliado con sus detalles | Q10 de reconciliación devuelve vacío |

### E. Ventajas medibles del SGBD

Las ventajas del SGBD se expresan como indicadores que el CVTM puede medir antes y después de la migración:

**TABLA 4.** VENTAJAS DEL SGBD EXPRESADAS COMO INDICADORES

| **Ventaja** | **Indicador** | **Meta** | **Cómo se mide** |
|---|---|---|---|
| Integridad | Registros huérfanos (citas, mascotas o ventas que apuntan a un cliente inexistente) | 0 | Consulta de anti-reunión entre cada FK y su tabla padre |
| Sin duplicados | Clientes con el mismo RUT | 0 | PK sobre Rut_Cliente; conteo agrupado por RUT |
| Agenda confiable | Veterinarios con dos citas activas en el mismo bloque | 0 | UNIQUE (Rut_Veterinario, Bloque_Activo); Q5 |
| Stock correcto | Productos con stock negativo | 0 | CHECK Stock ≥ 0 |
| Caja cuadrada | Ventas cuyo Monto_Venta difiere de la suma de sus líneas | 0 | Q10 de reconciliación al cierre diario |
| Confidencialidad | Roles sin función clínica que pueden leer Ficha_Medica | 0 de 4 (Recepcionista, Cajero, Encargado, Administrador) | Pruebas de privilegios con error 1142 |
| Rapidez de consulta | Tiempo para obtener el historial clínico de una mascota | ≤ 2 s con 50.000 fichas | Consulta Q1 con índices sobre las FK |
