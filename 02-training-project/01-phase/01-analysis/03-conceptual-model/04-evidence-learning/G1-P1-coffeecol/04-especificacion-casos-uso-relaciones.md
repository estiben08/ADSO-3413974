# 04 · Especificación del Diagrama de Casos de Uso UML y Justificación de Relaciones

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**RAP asociado:** 592373 · Elabora diagramas de casos de uso de acuerdo con los estándares actuales mediante UML (Criterio C4).

---

## 1. Archivos del Diagrama Entregados en esta Carpeta

- **Fuente editable Draw.io:** [`04-diagrama-casos-uso.drawio`](./04-diagrama-casos-uso.drawio)
- **Fuente editable Mermaid:** [`04-diagrama-casos-uso.mmd`](./04-diagrama-casos-uso.mmd)
- **Imagen vectorial SVG:** [`04-diagrama-casos-uso.svg`](./04-diagrama-casos-uso.svg)
- **Imagen PNG de alta resolución:** [`04-diagrama-casos-uso.png`](./04-diagrama-casos-uso.png)

![Diagrama de Casos de Uso UML](./04-diagrama-casos-uso.svg)

---

## 2. Actores Identificados (Fuera de la Frontera del Sistema)

| Actor | Tipo de Actor | Rol en el Dominio | Casos de Uso que Inicia o con los que Interactúa |
|---|---|---|---|
| **GestorComercial** | Primario | Formador del SENA responsable de dirigir la sesión en el categoría de café de especialidad, proyectar el Checkout/JWT, supervisar la compra y fidelización en tiempo real, registrar canjes de puntos y bonos justificadas y exportar reportes. | `CU-01`, `CU-03`, `CU-07`, `CU-08`, `CU-09` |
| **Cliente** | Primario | Estudiante registrado en CoffeeCol en una línea de producto de café que asiste presencialmente al tienda CoffeeCol, se conecta a la red WiFi institucional y escanea el pedido en checkout para registrar su compra y fidelización. | `CU-01`, `CU-05` |
| **Administrador** | Primario | Coordinador o apoyo administrativo encargado de configurar los datos maestros del centro: usuarios, roles, categorías y puntos de despacho de café, fichas e inscripción de clientes compradores. | `CU-01`, `CU-02`, `CU-09` |
| **Servicio Firebase Auth / Motor Puntos (Reloj)** | Secundario / Iniciador de eventos automáticos | Evento temporal interno/reloj que dispara la rotación automática del pedido en checkout cada 30 segundos mientras una sesión está activa y evalúa el cierre de ventana. | `CU-04` (rotación periódica), `CU-08` (expiración de ventana) |

---

## 3. Catálogo de Casos de Uso (10 Casos · Nombres en formato Verbo + Objeto)

> **Cumplimiento de la Regla de Arbitraje #1 (CRUD como casos de uso):** Las operaciones de creación, consulta, actualización e inactivación de usuarios, fichas, ambientes y listas de cafés favoritos comparten el mismo actor (`Administrador`) y el mismo objetivo de negocio (mantener actualizado el catálogo maestro académico), por lo que se agrupan en un único caso de uso `CU-02 Gestionar catálogo de cafés, categorías y usuarios`, evitando fragmentar CRUD sin justificación.

| Código | Nombre del Caso de Uso (Verbo + Objeto) | Actor Iniciador | Objetivo de Negocio | Requisitos que Atiende |
|---|---|---|---|---|
| **CU-01** | **Autenticar usuario** | `GestorComercial`, `ClienteRegistrado`, `Administrador` | Verificar la identidad y el estado activo del usuario mediante sus credenciales para habilitar las funciones propias de su perfil. | `RF-01` |
| **CU-02** | **Gestionar catálogo académico y usuarios** | `Administrador` | Administrar el ciclo de vida de usuarios (gestores comerciales, clientes compradores), categorías y puntos de despacho de café, fichas y listas de cafés favoritos masivas de clientes compradores por ficha. | `RF-02`, `RF-03` |
| **CU-03** | **Aperturar sesión de compra y fidelización** | `GestorComercial` | Iniciar formalmente la compra y fidelización de café de especialidad de una ficha en un ambiente y fecha determinados, registrando la tarifa de envío y precios reales en servidor y habilitando la ventana de escaneo. | `RF-04` |
| **CU-04** | **Generar ítem de pedido y token JWT dinámico firmado** | Caso base `CU-03` (`«include»`) / `Temporizador` | Producir y refrescar cada 30 segundos un pedido en checkout único con marca de tiempo y firma criptográfica de integridad para proyectar en la tienda virtual CoffeeCol. | `RF-05`, `RF-06` |
| **CU-05** | **Registrar compra y fidelización por checkout de pedido** | `ClienteRegistrado` | Asentar la presencia del cliente en la sesión activa a partir de la lectura del pedido en checkout proyectado en el categoría de café de especialidad. | `RF-07` |
| **CU-06** | **Validar tarifa y precios en servidor y firma del pedido en checkout** | Caso base `CU-05` (`«include»`) | Comprobar obligatoriamente que el pedido en checkout sea auténtico y vigente, que el aprendiz esté conectado a la misma tabla oficial de precios del catálogo en servidor y que no tenga un registro previo en la misma sesión. | `RF-08`, `RF-09` |
| **CU-07** | **Registrar compra y fidelización manual por canje de puntos** | `GestorComercial` (extiende a `CU-08`) | Permitir al gestor comercial asentar o corregir manualmente la compra y fidelización o bono de puntos de un cliente presente cuando este carece de dispositivo móvil o presenta falla técnica en línea, dejando traza del motivo. | `RF-10` |
| **CU-08** | **Monitorear compra y fidelización y cerrar sesión** | `GestorComercial` | Visualizar en tiempo real el listado de clientes compradores presentes, ausentes e intentos rechazados, y cerrar la ventana de registro consolidando las unidades críticas de inventario / alertas del día. | `RF-11` |
| **CU-09** | **Exportar reporte histórico de compra y fidelización** | `GestorComercial`, `Administrador` | Consultar el consolidado de compras y movimientos de puntos e unidades críticas de inventario / alertas filtrando por ficha, aprendiz o rango de fechas y descargarlo en archivo tabular compatible con hojas de cálculo. | `RF-12` |
| **CU-10** | **Generar alerta temprana de alerta operativa de pedido/stock** | Extiende a `CU-08` (`«extend»`) | Emitir automáticamente una alerta de seguimiento de quiebre de stock / abandono de compra cuando, al cerrar la sesión, un cliente alcanza o supera el umbral de 3 unidades críticas de inventario / alertas acumuladas en la ficha. | `RF-13` |

---

## 4. Justificación de Relaciones `«include»`, `«extend»` y Generalización (Regla de Arbitraje #2)

Cada relación incluida en el diagrama sigue estrictamente la semántica y dirección de flecha de UML 2.5:

| # | Tipo de Relación | Caso Origen (Flecha sale de) | Caso Destino (Flecha apunta a) | Punto de Extensión / Condición | Justificación en una línea (Por qué es `include` o `extend`) |
|---|---|---|---|---|---|
| **R-01** | `«include»` | `CU-03 Gestionar carrito y preliquidar pedido` | `CU-04 Calcular subtotal, tarifa de envío y puntos` | Obligatorio en cada ejecución | **Es `«include»`** porque ninguna sesión de compra y fidelización Checkout/JWT puede abrirse ni proyectarse sin generar obligatoriamente su primer ítem de pedido y token JWT firmado; la flecha va del caso base (`CU-03`) al caso incluido (`CU-04`). |
| **R-02** | `«include»` | `CU-05 Confirmar pedido en checkout` | `CU-06 Validar precios en servidor, stock y token JWT` | Obligatorio en cada ejecución | **Es `«include»`** porque todo intento de registro por checkout de pedido ejecuta siempre y sin excepción la verificación de vigencia, firma criptográfica, tarifa y precios en servidor y unicidad antes de aceptar la compra y fidelización; la flecha va del caso base (`CU-05`) al incluido (`CU-06`). |
| **R-03** | `«extend»` | `CU-07 Canjear recompensa o bono de puntos` | `CU-08 Gestionar ciclo de pedidos y fidelización` | **Punto de extensión:** *Excepción de dispositivo en línea*. **Condición:** `[aprendiz presente sin celular o con falla de interfaz de pago/checkout]` | **Es `«extend»`** porque el monitoreo y cierre de sesión funciona normalmente sin registros manuales; el ajuste manual solo ocurre opcionalmente cuando un cliente en el salón no puede confirmar el pedido en checkout; la flecha apunta hacia el caso base (`CU-08`). |
| **R-04** | `«extend»` | `CU-10 Generar alerta de stock crítico y reabastecimiento` | `CU-08 Gestionar ciclo de pedidos y fidelización` | **Punto de extensión:** *Consolidación de unidades críticas de inventario / alertas al cierre*. **Condición:** `[aprendiz acumula >= 3 unidades críticas de inventario / alertas en la ficha]` | **Es `«extend»`** porque la alerta de quiebre de stock / abandono de compra solo se dispara condicionalmente al cerrar la sesión si algún aprendiz ausente alcanza el umbral de tres o más fallas; la flecha apunta desde el caso que extiende (`CU-10`) hacia el caso base (`CU-08`). |
