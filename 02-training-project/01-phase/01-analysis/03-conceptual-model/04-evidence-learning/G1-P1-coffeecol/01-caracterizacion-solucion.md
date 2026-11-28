# 01 · Caracterización de la Solución de Software

**Proyecto:** Plataforma Web E-Commerce de Café Colombiano de Especialidad con Fidelización y Analítica — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**Ficha:** 3413974 · Análisis y Desarrollo de Software (ADSO)  
**Insumos reutilizados del repositorio:**
- `03-execute/14-week/02-optional-activity/CoffeeCol_Normativa.docx`
- `03-execute/14-week/02-optional-activity/CoffeeCol_Presentacion.pptx`
- `03-execute/14-week/02-optional-activity/CoffeeCol_Normativa.docx`
- `03-execute/14-week/02-optional-activity/CoffeeCol_Presentacion.pptx`
- `03-execute/14-week/02-optional-activity/CoffeeCol_Mockup.pptx`
- `03-execute/14-week/02-optional-activity/CoffeeCol_Normativa.docx (junto con SRS_CoffeeCol_TanticoCafe.docx y coffeecol.sql)`

---

## 1. Contexto y Problema de Negocio

Los pequeños y medianos productores de café de especialidad del departamento del Huila (particularmente en Neiva y Pitalito) cuentan con cafés de alta calidad reconocidos a nivel nacional e internacional (Geisha, Pink Bourbon, Tabi Anaeróbico, Tueste Claro/Medio/Oscuro y Cápsulas), pero carecen de canales digitales propios para comercializarlos directamente al consumidor final. La venta depende de intermediarios y pedidos informales por WhatsApp, y la ausencia de una plataforma centralizada impide controlar el catálogo, los pedidos, la fidelización por puntos y los indicadores de venta.

La solución **Plataforma E-Commerce CoffeeCol / Tantico Café (`coffeecol`)** resuelve esta problemática mediante una plataforma web de comercio electrónico (*E-Commerce*) con fidelización por puntos y panel analítico:
1. El **Visitante / Cliente Registrado** explora el mapa interactivo SVG de los 37 municipios cafeteros del Huila, filtra el catálogo de 25 productos en 5 categorías (`tueste-claro`, `tueste-medio`, `tueste-oscuro`, `capsulas`, `origen-especial`) y gestiona su carrito persistente con cálculo automático de envío (`$12.000 COP` o gratis desde `$150.000 COP`).
2. El **Cliente Registrado** se autentica (mediante Firebase Authentication Google Sign-In / Magic Link), guarda sus favoritos y direcciones, confirma su pedido en el checkout y acumula puntos de fidelización (niveles **Espresso <500**, **Plata 500–999** y **Oro >=1000**, más bono anual de 100 puntos de cumpleaños).
3. El **Administrador** accede al panel protegido con `JWT (HS256)` y límite de intentos (`rate-limiting`), donde el servidor recalcula en backend los precios reales del catálogo contra manipulación desde el cliente (`RNF-006`), gestiona el ciclo del pedido (`pendiente → procesando → enviado → entregado / cancelado`) y exporta reportes con KPIs y gráficos estadísticos en CSV y Excel/PDF.

---

## 2. Caracterización bajo los 4 Aspectos Obligatorios (Criterio C1 · RAP 592375)

Para seleccionar de manera objetiva la metodología de desarrollo y planear las actividades de análisis, se caracteriza el proyecto en las cuatro dimensiones exigidas por la guía:

| # | Aspecto de Caracterización | Valor / Perfil en el Proyecto `coffeecol` | Evidencia e Implicación para la Fase de Análisis |
|---|---|---|---|
| **1** | **Tipo de proyecto y criticidad** | **Plataforma web de comercio electrónico (E-Commerce) de café de especialidad con carrito persistente, checkout validado en servidor, fidelización por puntos y panel analítico** (monolito modular MVC con visualización asíncrona de Checkout/JWT, validación criptográfica HMAC, verificación de tarifa y precios en servidor y reportes CSV). Alcance de tamaño mediano-pequeño (MVP académico operativo) con alta exigencia en integridad de datos y tiempos de respuesta en ráfagas de compra (30–40 clientes concurrentes navegando y confirmando pedidos en hora pico promocional). | Requiere modelar con precisión las reglas de negocio antifraude (`RN-01` a `RN-06`), los flujos de validación de stock y precios en el checkout y la estructura relacional en 3FN que garantice integridad de pedidos y puntos. |
| **2** | **Tamaño y perfil del equipo** | **Equipo pequeño (1 a 3 aprendices desarrolladores del programa ADSO, con ajuste y consolidación individual por `@estiben08`)**, roles multifuncionales (analista, diseñador, desarrollador full-stack Python/MySQL y verificador QA) y dedicación parcial de 12 a 18 horas semanales combinadas con sesiones formativas. | Un equipo pequeño con roles compartidos no puede sostener una burocracia documental pesada; necesita artefactos visuales claros (UML, prototipos navegables y listas de chequeo verificables) que guíen directamente la construcción. |
| **3** | **Estabilidad de los requisitos** | **Estabilidad media-alta en el núcleo funcional, con evolución iterativa en mecanismos antifraude y reportes.** El objetivo nuclear (gestionar fichas, abrir sesión, mostrar Checkout/JWT, confirmar en checkout y exportar compra y fidelización) está bien definido en el SRS (`SRS_CoffeeCol_TanticoCafe.docx` y `coffeecol.sql`), pero las reglas operativas de tienda/tostaduría (tarifa de envío gratuito desde $150.000 COP, niveles del club de puntos Espresso/Plata/Oro con bono anual de cumpleaños, y alertas automáticas de stock crítico por debajo de 5 unidades) evolucionaron a partir de pruebas en ambiente real. | Exige una metodología que permita congelar el alcance de cada iteración corta pero aceptar refinamientos en los criterios de aceptación entre iteraciones tras validar con usuarios reales. |
| **4** | **Disponibilidad del cliente / usuarios** | **Alta y periódica (retroalimentación semanal en sesiones de seguimiento del proyecto).** Los actores reales del dominio (el gestor comercial evaluador y los integrantes del proyecto formativo CoffeeCol de la ficha 3413974) están disponibles en las sesiones presenciales de cada semana para revisar prototipos, probar el flujo de carrito, checkout, puntos y reportes de CoffeeCol y validar reportes. | Favorece ciclos cortos de inspección y adaptación con demostraciones funcionales y validación temprana de mockups, en lugar de esperar hasta el final del semestre para validar el sistema. |

---

## 3. Resumen de Componentes Funcionales y Restricciones del Caso

- **Actores identificados:**
  - **Primarios:** `GestorComercial` (administra el ciclo de estados de los pedidos, verifica inventario de lotes de café, gestiona canjes de puntos y exporta reportes de ventas), `ClienteRegistrado` (autentica su identidad y registra compra y fidelización comprando en línea el Checkout/JWT vigente desde la red de la plataforma CoffeeCol), `Administrador` (administra usuarios, centros, ambientes, fichas y listas de cafés favoritos).
  - **Secundario / Iniciador temporal:** `Servicio Firebase Auth / Motor Puntos (Reloj)` (valida tokens de identidad Firebase OAuth / Magic Link, acredita el bono anual de 100 puntos de cumpleaños y evalúa alertas de stock crítico).
- **Restricciones operativas y técnicas:**
  - Operación desde navegador web móvil y de escritorio sin exigir instalación de aplicaciones nativas en tiendas (`App Store` / `Play Store`).
  - Sin integración directa por API privada con ERP / Catálogo Cafetero (la interoperabilidad se realiza mediante importación/exportación estructurada en CSV/Excel).
  - Tiempo de respuesta en validación y confirmación de checkout inferior a 1,5 segundos bajo concurrencia en hora pico (30 a 35 clientes simultáneos).
