# 05 · Interpretación del Informe de Requisitos y Matriz Requisito → Caso de Uso

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08`  
**RAP asociado:** 592373 · Interpreta el informe de requisitos para modelar las funciones del software (Criterio C3).

---

## 1. Distinción entre Requisitos Funcionales (RF), No Funcionales (RNF) y Reglas de Negocio (RN)

A partir de los insumos de requisitos del repositorio (`03-execute/14-week/02-optional-activity/CoffeeCol_Normativa.docx`, `03-execute/14-week/02-optional-activity/CoffeeCol_Presentacion.pptx` y `03-execute/14-week/02-optional-activity/CoffeeCol_Normativa.docx (junto con SRS_CoffeeCol_TanticoCafe.docx y coffeecol.sql)`), se depuró y normalizó el catálogo separando estrictamente **comportamientos observables del sistema (RF)** de **atributos de calidad y restricciones (RNF)**:

- **Requisitos Funcionales (RF-01 a RF-13):** Definen *qué hace* el sistema ante los estímulos de los actores (`GestorComercial`, `ClienteRegistrado`, `Administrador`, `Temporizador`). Cada RF se modela mediante uno o más casos de uso.
- **Requisitos No Funcionales (RNF-01 a RNF-05):** Definen *cómo o bajo qué cualidades y restricciones* opera el sistema (rendimiento, seguridad criptográfica, adaptabilidad móvil, disponibilidad y mantenibilidad). No son casos de uso independientes, sino restricciones transversales que condicionan los flujos y la arquitectura.

---

## 2. Matriz de Trazabilidad Requisito Funcional → Caso de Uso (100 % de Cobertura)

| ID Requisito | Descripción del Requisito Funcional (SRS consolidado) | Prioridad MoSCoW | Caso(s) de Uso que lo Atiende(n) | Actor(es) Involucrado(s) | Estado de Cobertura |
|---|---|---|---|---|---|
| **RF-01** | El sistema debe autenticar a los usuarios registrados (administradores, gestores comerciales y clientes compradores) validando su documento de identidad, contraseña y estado activo, redirigiéndolos a las funciones autorizadas para su rol. | *Must Have* | `CU-01 Autenticar usuario (Firebase / JWT Admin)` | `Administrador`, `GestorComercial`, `ClienteRegistrado` | **Cubierto (100 %)** |
| **RF-02** | El sistema debe permitir al administrador registrar, consultar, actualizar e inactivar las 5 categorías de café, los productos del catálogo (con origen, gramaje, precio, stock e imagen), las sedes de tostaduría y los usuarios. | *Must Have* | `CU-02 Gestionar catálogo de cafés, categorías y usuarios` | `Administrador` | **Cubierto (100 %)** |
| **RF-03** | El sistema debe permitir a los clientes registrados marcar y gestionar sus cafés favoritos (wishlist N:M) y sus direcciones de envío habituales sin duplicar registros en la base de datos. | *Should Have* | `CU-02 Gestionar catálogo de cafés, categorías y usuarios` | `Administrador` | **Cubierto (100 %)** |
| **RF-04** | El sistema debe permitir al cliente agregar productos de café al carrito de compras persistente, modificar cantidades o eliminar ítems, validando la existencia y disponibilidad del producto en el catálogo. | *Must Have* | `CU-03 Gestionar carrito y preliquidar pedido` | `GestorComercial` | **Cubierto (100 %)** |
| **RF-05** | El sistema debe calcular automáticamente en el carrito el subtotal de los cafés seleccionados y aplicar la regla de tarifa de envío ($12.000 COP estándar o envío gratuito $0 COP para compras >= $150.000 COP). | *Must Have* | `CU-04 Calcular subtotal, tarifa de envío y puntos` *(incluido por `CU-03`)* | `GestorComercial`, `Temporizador` | **Cubierto (100 %)** |
| **RF-06** | El sistema debe preliquidar en tiempo real los puntos de fidelización que otorgará la compra y actualizar el contador flotante (FAB) y el resumen del carrito ante cualquier cambio de cantidades. | *Must Have* | `CU-04 Calcular subtotal, tarifa de envío y puntos` *(iniciado por `Temporizador`)* | `Temporizador`, `GestorComercial` | **Cubierto (100 %)** |
| **RF-07** | El sistema debe presentar un formulario de checkout que capture y valide los datos de envío del cliente registrado y confirme el pedido generando un número de orden único (#PED-2026-XXXX). | *Must Have* | `CU-05 Confirmar pedido en checkout` | `ClienteRegistrado` | **Cubierto (100 %)** |
| **RF-08** | El sistema debe verificar en cada petición de checkout y API la firma del token de sesión (JWT HS256 / Firebase) y recalcular en el servidor el total del pedido a partir de los precios reales del catálogo MySQL (RNF-006). | *Must Have* | `CU-06 Validar precios en servidor, stock y token JWT` *(incluido por `CU-05`)* | `ClienteRegistrado` | **Cubierto (100 %)** |
| **RF-09** | El sistema debe verificar de forma atómica el stock disponible antes de confirmar el pedido, descontar las unidades compradas, acreditar los puntos ganados en el historial y auditar cualquier transacción rechazada. | *Must Have* | `CU-06 Validar precios en servidor, stock y token JWT` *(incluido por `CU-05`)* | `ClienteRegistrado` | **Cubierto (100 %)** |
| **RF-10** | El sistema debe clasificar al cliente según sus puntos en los niveles Espresso (<500), Plata (500–999) u Oro (>=1000), otorgar el bono anual de 100 puntos por cumpleaños y permitir el canje de recompensas (300, 500 y 1000 pts) dejando traza en el historial. | *Should Have* | `CU-07 Canjear recompensa o bono de puntos` *(extiende a `CU-08`)* | `GestorComercial` | **Cubierto (100 %)** |
| **RF-11** | El sistema debe permitir al administrador y gestor comercial listar y filtrar los pedidos en tiempo real, consultar el detalle de ítems de cada orden y actualizar su estado dentro del ciclo: pendiente → procesando → enviado → entregado o cancelado. | *Must Have* | `CU-08 Gestionar ciclo de pedidos y fidelización` | `GestorComercial` | **Cubierto (100 %)** |
| **RF-12** | El sistema debe permitir al gestor comercial y al administrador consultar el historial de compra y fidelización filtrando por ficha, cliente registrado y rango de fechas, y exportar el consolidado en formato CSV/Excel. | *Should Have* | `CU-09 Exportar reporte analítico de ventas y KPIs` | `GestorComercial`, `Administrador` | **Cubierto (100 %)** |
| **RF-13** | El sistema debe generar automáticamente una alerta temprana de riesgo de quiebre de stock / abandono de compra cuando, al cierre de una sesión, un cliente acumule 3 o más unidades críticas de inventario / alertas en la ficha. | *Could Have* | `CU-10 Generar alerta de stock crítico y reabastecimiento` *(extiende a `CU-08`)* | `GestorComercial` | **Cubierto (100 %)** |

### Resumen de Cobertura Funcional
- **Total de Requisitos Funcionales en el SRS:** 13 (`RF-01` a `RF-13`).
- **Requisitos Funcionales cubiertos por Casos de Uso:** 13 de 13 (**100 % de cobertura**, superando el mínimo exigible del 90 %).
- **Requisitos Funcionales no cubiertos:** 0 (ninguno).

---

## 3. Catálogo de Requisitos No Funcionales (RNF) y su Relación con los Casos de Uso

Los Requisitos No Funcionales no se modelan como óvalos de casos de uso (pues no son objetivos de negocio iniciados por un actor), sino como restricciones de calidad verificables aplicadas sobre los casos de uso correspondientes:

| ID RNF | Categoría (ISO/IEC 25010) | Descripción y Métrica Verificable | Casos de Uso a los que Condiciona |
|---|---|---|---|
| **RNF-01** | **Eficiencia de desempeño** | La validación de un checkout de pedido (`CU-05`/`CU-06`) y la confirmación en pantalla deben responder en un tiempo menor o igual a **1,5 segundos** en el percentil 95 (`p95 <= 1,5 s`) bajo una carga concurrente de **30 a 35 clientes** confirmando pedidos en hora pico. | `CU-04`, `CU-05`, `CU-06`, `CU-08` |
| **RNF-02** | **Seguridad (Confidencialidad e Integridad)** | Las contraseñas deben almacenarse exclusivamente mediante hash irreversible con sal criptográfica (`bcrypt` / `Argon2id`), los tokens de sesión deben firmarse con `JWT (HS256)` y los precios deben recalcularse en el servidor y todo el tráfico entre navegador y servidor debe viajar cifrado sobre `HTTPS (TLS 1.3)`. | `CU-01`, `CU-04`, `CU-05`, `CU-06` |
| **RNF-03** | **Usabilidad y Compatibilidad Móvil** | La interfaz de tienda virtual, mapa SVG del Huila, carrito y checkout debe ser 100 % responsiva (*Mobile-First*, desde `360px` de ancho) y operar directamente en navegadores móviles estándar (Chrome Android / Safari iOS) sin instalar aplicaciones nativas. | `CU-01`, `CU-05`, `CU-08` |
| **RNF-04** | **Fiabilidad y Disponibilidad** | El sistema debe garantizar una disponibilidad operativa mínima del **99,5 % mensual** durante la operación comercial continua de la tienda en línea (24/7, con ventana prioritaria de 6:00 a. m. a 10:00 p. m.) y mantener integridad transaccional para evitar pérdida o duplicidad de registros. | `CU-03`, `CU-05`, `CU-08`, `CU-09` |
| **RNF-05** | **Mantenibilidad (Modularidad)** | El software debe estructurarse separando estrictamente las capas de presentación, lógica de negocio/validación y persistencia de datos, permitiendo incorporar nuevas reglas de validación de compra y fidelización sin modificar los controladores existentes. | Todos (`CU-01` a `CU-10`) |
