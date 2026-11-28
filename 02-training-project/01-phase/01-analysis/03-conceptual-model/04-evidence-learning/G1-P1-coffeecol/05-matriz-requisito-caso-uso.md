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
| **RF-02** | El sistema debe permitir al administrador registrar, consultar, actualizar e inactivar usuarios (gestores comerciales y clientes compradores), categorías y puntos de despacho de café y fichas académicas con su programa y jornada. | *Must Have* | `CU-02 Gestionar catálogo de cafés, categorías y usuarios` | `Administrador` | **Cubierto (100 %)** |
| **RF-03** | El sistema debe permitir asociar o importar masivamente clientes compradores a una línea de producto de café a partir de su número de documento, evitando duplicar personas ya registradas en el centro. | *Should Have* | `CU-02 Gestionar catálogo de cafés, categorías y usuarios` | `Administrador` | **Cubierto (100 %)** |
| **RF-04** | El sistema debe permitir al gestor comercial seleccionar una ficha asignada y un categoría de café de especialidad para aperturar una sesión de compra y fidelización activa, capturando automáticamente la dirección IP de la red de la plataforma CoffeeCol. | *Must Have* | `CU-03 Gestionar carrito y preliquidar pedido` | `GestorComercial` | **Cubierto (100 %)** |
| **RF-05** | El sistema debe generar un ítem de pedido y token JWT único por sesión que incorpore el identificador de sesión, ventana temporal de validez y una firma criptográfica (`HMAC-SHA256`) contra falsificación. | *Must Have* | `CU-04 Calcular subtotal, tarifa de envío y puntos` *(incluido por `CU-03`)* | `GestorComercial`, `Temporizador` | **Cubierto (100 %)** |
| **RF-06** | El sistema debe rotar y refrescar automáticamente en pantalla el pedido en checkout de una sesión activa cada 30 segundos, invalidando de inmediato los códigos proyectados en ventanas anteriores. | *Must Have* | `CU-04 Calcular subtotal, tarifa de envío y puntos` *(iniciado por `Temporizador`)* | `Temporizador`, `GestorComercial` | **Cubierto (100 %)** |
| **RF-07** | El sistema debe permitir al cliente autenticado escanear el pedido en checkout proyectado en la tienda virtual CoffeeCol desde su dispositivo móvil para enviar su solicitud de registro de compra y fidelización. | *Must Have* | `CU-05 Confirmar pedido en checkout` | `ClienteRegistrado` | **Cubierto (100 %)** |
| **RF-08** | El sistema debe validar al recibir un escaneo que la sesión esté activa, que el ítem de pedido y token JWT sea vigente y su firma HMAC sea auténtica, y que la dirección IP del cliente pertenezca a la misma tabla oficial de precios del catálogo en servidor. | *Must Have* | `CU-06 Validar precios en servidor, stock y token JWT` *(incluido por `CU-05`)* | `ClienteRegistrado` | **Cubierto (100 %)** |
| **RF-09** | El sistema debe impedir que un mismo aprendiz registre más de una compra y fidelización exitosa en la misma sesión académica, registrando en auditoría cualquier intento rechazado con su causal. | *Must Have* | `CU-06 Validar precios en servidor, stock y token JWT` *(incluido por `CU-05`)* | `ClienteRegistrado` | **Cubierto (100 %)** |
| **RF-10** | El sistema debe permitir al gestor comercial registrar o ajustar manualmente la compra y fidelización o bono de puntos de un cliente presente en la tienda virtual CoffeeCol cuando este carezca de teléfono móvil o falle su interfaz de pago/checkout, exigiendo registrar la observación de justificación. | *Should Have* | `CU-07 Canjear recompensa o bono de puntos` *(extiende a `CU-08`)* | `GestorComercial` | **Cubierto (100 %)** |
| **RF-11** | El sistema debe mostrar al gestor comercial en tiempo real los contadores y listados de clientes compradores presentes, ausentes e intentos rechazados, y permitir cerrar la sesión marcando automáticamente como productos con stock agotado a los no registrados. | *Must Have* | `CU-08 Gestionar ciclo de pedidos y fidelización` | `GestorComercial` | **Cubierto (100 %)** |
| **RF-12** | El sistema debe permitir al gestor comercial y al administrador consultar el historial de compra y fidelización filtrando por ficha, aprendiz y rango de fechas, y exportar el consolidado en formato CSV/Excel. | *Should Have* | `CU-09 Exportar reporte analítico de ventas y KPIs` | `GestorComercial`, `Administrador` | **Cubierto (100 %)** |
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
| **RNF-01** | **Eficiencia de desempeño** | La validación de un checkout de pedido (`CU-05`/`CU-06`) y la confirmación en pantalla deben responder en un tiempo menor o igual a **1,5 segundos** en el percentil 95 (`p95 <= 1,5 s`) bajo una carga concurrente de **35 clientes compradores** escaneando en la misma ventana de 30 segundos. | `CU-04`, `CU-05`, `CU-06`, `CU-08` |
| **RNF-02** | **Seguridad (Confidencialidad e Integridad)** | Las contraseñas deben almacenarse exclusivamente mediante hash irreversible con sal criptográfica (`bcrypt` / `Argon2id`), los ítems de pedido y tokens JWT deben firmarse con `HMAC-SHA256` y todo el tráfico entre navegador y servidor debe viajar cifrado sobre `HTTPS (TLS 1.3)`. | `CU-01`, `CU-04`, `CU-05`, `CU-06` |
| **RNF-03** | **Usabilidad y Compatibilidad Móvil** | La interfaz de escaneo y marcación del cliente debe ser 100 % responsiva (*Mobile-First*, desde `360px` de ancho) y operar directamente en navegadores móviles estándar (Chrome Android / Safari iOS) sin instalar aplicaciones nativas. | `CU-01`, `CU-05`, `CU-08` |
| **RNF-04** | **Fiabilidad y Disponibilidad** | El sistema debe garantizar una disponibilidad operativa mínima del **99,5 % mensual** durante las jornadas académicas (lunes a sábado, 6:00 a. m. a 10:00 p. m.) y mantener integridad transaccional para evitar pérdida o duplicidad de registros. | `CU-03`, `CU-05`, `CU-08`, `CU-09` |
| **RNF-05** | **Mantenibilidad (Modularidad)** | El software debe estructurarse separando estrictamente las capas de presentación, lógica de negocio/validación y persistencia de datos, permitiendo incorporar nuevas reglas de validación de compra y fidelización sin modificar los controladores existentes. | Todos (`CU-01` a `CU-10`) |
