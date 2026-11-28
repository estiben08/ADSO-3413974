# 08 · Informe de Análisis del Software (Anexo E)

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974 · Análisis y Desarrollo de Software (ADSO)  
**Competencia:** 220501093 · Evaluar requisitos de la solución de software de acuerdo con metodologías de análisis y estándares  
**RAP asociado:** 592373 · Documenta las actividades de análisis a través de un informe (Criterio C8).

---

## 1. Requisitos Interpretados (Funcionales, No Funcionales y Reglas de Negocio)

El análisis del proyecto **Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)** parte de la necesidad operativa identificada en los categorías y puntos de despacho de café presencial del SENA: dotar a los productores y comercializadores de café especial del Huila (Tantico Café) de un canal digital propio de comercio electrónico con fidelización por puntos y analítica de ventas. A partir de los insumos levantados en las semanas 12 a 15 (entrega CoffeeCol en semana 14) (`CoffeeCol_Normativa.docx`, `documento_unificado_proyecto (1).md` y `SRS_CoffeeCol_TanticoCafe.docx` y `coffeecol.sql`), se depuró y formalizó la especificación de requisitos en tres bloques:

### 1.1 Requisitos Funcionales (`RF-01` a `RF-13`)
- **Acceso y administración académica (`RF-01` a `RF-03`):** Autenticación diferenciada por rol (`Administrador`, `GestorComercial`, `ClienteRegistrado`), gestión del catálogo maestro de usuarios, ambientes y líneas de productos de café, e inscripción/importación masiva de clientes compradores por ficha sin duplicidad de registros.
- **Preliquidación de carrito y carrito persistente y checkout validado con JWT (`RF-04` a `RF-06`):** Preliquidación de carrito de compra y fidelización por ficha y ambiente capturando la tarifa de envío y precios reales en servidor, generación de ítem de pedido y token JWT firmado criptográficamente (`HMAC-SHA256`) y actualización automática del código en pantalla en cada operación de compra.
- **Marcación móvil y validación Transaccional Antifraude (`RF-07` a `RF-09`):** Checkout del pedido en checkout desde el navegador móvil del cliente, verificación simultánea de vigencia temporal, autenticidad de firma, pertenencia a la misma tabla oficial de precios del catálogo en servidor e inexistencia de compra y fidelización duplicada en la misma sesión, con auditoría de rechazos.
- **Reserva / Canje, monitoreo, reportes y alertas (`RF-10` a `RF-13`):** Registro manual auditado para clientes compradores presentes sin dispositivo funcional, monitoreo en vivo de presentes/pendientes/rechazos con cierre consolidado de unidades críticas de inventario / alertas, exportación histórica en CSV/Excel por filtros de fecha y ficha, y generación automática de alertas tempranas de quiebre de stock / abandono de compra al acumular 3 o más alertas de stock (`RN-06`).

### 1.2 Requisitos No Funcionales (`RNF-01` a `RNF-05`)
- **`RNF-01` (Desempeño):** Tiempo de respuesta en validación de checkout de pedido `<= 1,5 segundos` (`p95`) con 35 clientes compradores concurrentes en una ventana de tiempo real.
- **`RNF-02` (Seguridad):** Hash de contraseñas con sal (`bcrypt`/`Argon2id`), firma `HMAC-SHA256` en ítems de pedido y tokens JWT y cifrado de canal `HTTPS / TLS 1.3`.
- **`RNF-03` (Usabilidad Móvil):** Interfaz web *Mobile-First* (`>= 360px`) operable desde cualquier navegador móvil estándar sin instalación de apps nativas.
- **`RNF-04` (Disponibilidad e Integridad):** Disponibilidad del `99,5 % mensual` en horario comercial operativo e integridad transaccional de registros únicos por sesión.
- **`RNF-05` (Mantenibilidad):** Separación modular entre presentación, reglas de negocio/validación y persistencia de datos.

---

## 2. Síntesis y Enlaces a los Modelos de Análisis Elaborados

Siguiendo la metodología **Scrum** seleccionada y justificada en el Producto 1, se construyeron y verificaron los siguientes modelos coherentes entre sí:

| Modelo / Artefacto de Análisis | Ubicación Relativa | Alcance y Elementos Modelados |
|---|---|---|
| **Caracterización, Metodología Scrum y Plan de Análisis** | [`../G1-P1-coffeecol/01-caracterizacion-solucion.md`](../G1-P1-coffeecol/01-caracterizacion-solucion.md) · [`02-comparacion-seleccion-metodologia.md`](../G1-P1-coffeecol/02-comparacion-seleccion-metodologia.md) · [`03-plan-actividades-analisis.md`](../G1-P1-coffeecol/03-plan-actividades-analisis.md) | Caracterización en 4 dimensiones, comparación de RUP, Scrum, XP y RAD (puntaje Scrum: `4,89/5,0`) y plan de 8 actividades en 2 Sprints con *Definition of Done*. |
| **Diagrama de Casos de Uso UML y Matriz RF → CU** | [`../G1-P1-coffeecol/04-diagrama-casos-uso.svg`](../G1-P1-coffeecol/04-diagrama-casos-uso.svg) · [`04-especificacion-casos-uso-relaciones.md`](../G1-P1-coffeecol/04-especificacion-casos-uso-relaciones.md) · [`05-matriz-requisito-caso-uso.md`](../G1-P1-coffeecol/05-matriz-requisito-caso-uso.md) | **10 casos de uso** (Verbo + Objeto), 3 actores primarios (`GestorComercial`, `ClienteRegistrado`, `Administrador`) y 1 secundario (`Temporizador`), 2 relaciones `«include»`, 2 `«extend»` y cobertura del 100 % de los 13 RF. |
| **Diagramas de Actividades UML (3 casos críticos)** | [`./01-diagramas-actividades.md`](./01-diagramas-actividades.md) · [`01-actividad-cu03-carrito-envio.svg`](./01-actividad-cu03-carrito-envio.svg) · [`01-actividad-cu05-checkout-pedido.svg`](./01-actividad-cu05-checkout-pedido.svg) · [`01-actividad-cu08-gestion-pedidos.svg`](./01-actividad-cu08-gestion-pedidos.svg) | **3 diagramas de actividades** (`CU-03`, `CU-05`, `CU-08`) con calles por actor/sistema, decisiones con guardas entre corchetes `[...]` y barras de concurrencia `Fork/Join`. |
| **Plantillas Extendidas de Casos de Uso (Anexo A)** | [`./02-plantillas-casos-uso-extendidos.md`](./02-plantillas-casos-uso-extendidos.md) | **4 plantillas extendidas** (`CU-03`, `CU-05`, `CU-08`, `CU-09`) con 7–8 pasos principales, 2 flujos alternos y 2 excepciones cada una, sin detalles de implementación. |
| **Modelo de Dominio Conceptual** | [`./03-modelo-dominio.md`](./03-modelo-dominio.md) · [`03-modelo-dominio.svg`](./03-modelo-dominio.svg) · [`03-modelo-dominio.drawio`](./03-modelo-dominio.drawio) | **11 clases conceptuales** con 3 a 5 atributos de negocio cada una, sin métodos ni FK, generalización `Persona` y clase de asociación `ProductoFavorito`. |
| **Modelo Entidad-Relación (MER)** | [`./04-modelo-entidad-relacion.md`](./04-modelo-entidad-relacion.md) · [`04-modelo-entidad-relacion.svg`](./04-modelo-entidad-relacion.svg) · [`04-modelo-entidad-relacion.drawio`](./04-modelo-entidad-relacion.drawio) | **8 entidades** en notación Pata de Gallo con cardinalidad `(mín, máx)` y participación, relación `N:M` resuelta en `USUARIO_FAVORITO`, entidad débil `PEDIDO_ITEM` y relación recursiva en `USUARIO`. |
| **Prototipo Inicial (Mockups Rotulados)** | [`./05-prototipo-inicial-mockups.md`](./05-prototipo-inicial-mockups.md) · `05-pantalla-1..4.svg` y `.png` | **4 pantallas visuales** rotuladas explícitamente con los casos de uso `CU-03/CU-04`, `CU-05/CU-06`, `CU-07/CU-08` y `CU-09/CU-10`. |
| **Matriz de Trazabilidad Total (Anexo C)** | [`./09-matriz-trazabilidad.md`](./09-matriz-trazabilidad.md) | Trazabilidad horizontal del **100 % de los 13 requisitos funcionales** a través de todos los artefactos de análisis. |

---

## 3. Resultado de la Verificación (Criterios que Cumplen y Hallazgos Detectados)

Se diseñó y aplicó el instrumento [`06-lista-chequeo-validacion.md`](./06-lista-chequeo-validacion.md) compuesto por **18 criterios verificables** (incluyendo 5 criterios de cobertura y trazabilidad):

- **En la Primera Verificación (sobre los insumos originales del año):** Cumplieron **12 de 18 criterios (66,7 %)** y se detectaron **6 incumplimientos (`No`)** en los criterios `#1` (cobertura de requisitos y casos implícitos), `#5` (cantidad y nombrado de casos de uso), `#6` (relaciones `«include»` y `«extend»`), `#10` (lenguaje técnico de implementación dentro de flujos de casos de uso), `#12` (métodos y llaves foráneas dentro del esquema de clases conceptual) y `#13` (MER incompleto sin entidad débil ni relación recursiva).
- **En la Segunda Verificación (tras aplicar las correcciones):** Cumplen **18 de 18 criterios (100 %)** con evidencia verificable en cada archivo.

---

## 4. Resumen de Ajustes Realizados y Conclusión de Preparación para Diseño

Los **6 hallazgos** fueron corregidos y documentados con su estado *Antes* y *Después* en [`07-registro-ajustes-segunda-verificacion.md`](./07-registro-ajustes-segunda-verificacion.md):
1. Se amplió el SRS de 5 a **13 Requisitos Funcionales** y **5 No Funcionales**, eliminando casos implícitos y logrando 100 % de cobertura.
2. Se reestructuró el diagrama de casos de uso a **10 casos** con sintaxis «Verbo + Objeto» y agrupación justificada del CRUD maestro en `CU-02`.
3. Se formalizaron las relaciones `«include»` (`CU-03 -> CU-04`, `CU-05 -> CU-06`) y `«extend»` (`CU-07 -> CU-08`, `CU-10 -> CU-08`) respetando la dirección de flecha UML.
4. Se eliminaron todas las referencias a tecnologías (`Flask`, `SQL`, nombres de tablas) de las 4 plantillas extendidas y se alinearon todas sus ramas con los 3 diagramas de actividades.
5. Se depuró el Modelo de Dominio a **11 clases conceptuales** sin métodos ni claves foráneas, añadiendo la jerarquía `Persona` y la clase de asociación `ProductoFavorito`.
6. Se completó el MER con **8 entidades**, resolviendo la relación `N:M` en `USUARIO_FAVORITO`, modelando la entidad débil `PEDIDO_ITEM` y la relación recursiva `id_cliente_referente`.

**Conclusión:** El modelo conceptual del proyecto `coffeecol` es completo, internamente consistente y 100 % trazable a los requisitos del cliente, quedando listo como línea base de entrada para la **Guía 2 (Diseño de la Solución y Arquitectura)**.
