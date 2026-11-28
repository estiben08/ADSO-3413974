# A6 · Vista de Despliegue del Software

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**RAP asociado:** 593103 (01) · Crea la vista de despliegue del software para determinar condiciones de la implantación de la solución informática (Criterio 6).

---

## 1. Archivos de la Vista de Despliegue

- **Fuente editable Draw.io:** [`A6-vista-despliegue.drawio`](./A6-vista-despliegue.drawio)
- **Imagen vectorial SVG:** [`A6-vista-despliegue.svg`](./A6-vista-despliegue.svg)
- **Imagen PNG:** [`A6-vista-despliegue.png`](./A6-vista-despliegue.png)

![Vista de Despliegue UML](./A6-vista-despliegue.svg)

---

## 2. Diagrama de Despliegue en Mermaid

```mermaid
flowchart LR
  subgraph LAN_TIENDA["Red de Sede Local del Ambiente SENA (HTTPS / API REST CoffeeCol · WiFi 6 / Ethernet)"]
    N1["<<device>>
Nodo 1: PC / Monitor Administrativo Tienda CoffeeCol GestorComercial
SO: Windows 11 / Navegador Web
Artefacto: UI Visualizacion Checkout/JWT + Dashboard AJAX"]
    N2["<<device>>
Nodo 2: Smartphone Cliente (x35 concurrentes)
SO: Android / iOS · Navegador Movil
Artefacto: Cliente Web Movil Carrito y Checkout Web"]
  end

  subgraph DMZ_APP["Nodo 3: Servidor de Aplicacion (Linux Ubuntu 24.04 LTS / Docker)"]
    NGINX["<<executionEnvironment>>
Nginx 1.26 Reverse Proxy
Artefacto: Terminacion TLS 1.3 + X-Forwarded-For"]
    GUNICORN["<<executionEnvironment>>
Python 3.12 + Gunicorn WSGI (4 workers)
Artefacto: coffeecol-ecommerce-app.whl (Capas 1, 2 y 3)"]
    NGINX -- "HTTP / WSGI TCP 8000 (Loopback)" --> GUNICORN
  end

  subgraph PRIV_DB["Nodo 4: Servidor de Base de Datos (Red Privada Interna)"]
    MYSQL["<<databaseServer>>
MySQL 8.0 Engine
Artefactos: esquema_coffeecol.sql (11 tablas 3FN)
+ Agente Backup Diario Cifrado"]
  end

  N1 -- "HTTPS / JSON · TCP 443 (TLS 1.3)" --> NGINX
  N2 -- "HTTPS / JSON · TCP 443 (TLS 1.3)" --> NGINX
  GUNICORN -- "Protocolo MySQL · TCP 3306 (Red privada + Pool 20 conex.)" --> MYSQL
```

---

## 3. Especificación de Nodos, Artefactos Alojados, Protocolos/Puertos y Decisiones frente a RNF

Se definen **4 nodos físicos/virtuales de despliegue** (superando el mínimo exigible de 3 nodos), especificando para cada uno los artefactos que aloja, el protocolo y puerto exacto de cada conexión, y la decisión técnica que responde a los Requisitos No Funcionales:

| # | Nodo de Despliegue | Artefactos que Aloja | Conexión (Protocolo y Puerto) | Decisión de Despliegue que Responde a un RNF |
|---|---|---|---|---|
| **1** | **`Nodo 1: Cliente Tienda CoffeeCol (PC del GestorComercial + Pantalla/Monitor Administrativo)`** | - Navegador Web Estándar (Chrome/Edge).<br>- Artefacto cliente: `ui-catalogo-carrito.js` + `dashboard-monitoreo.html` (actualización asíncrona de Checkout/JWT en tiempo real y refresco de lista cada 10 s). | **`HTTPS sobre TCP/443 (TLS 1.3)`** hacia el Nodo 3 (`Servidor de Aplicación`), dentro de la red segura de sede del ambiente (`HTTPS / API REST CoffeeCol`). | **Responde a `RNF-02` (Seguridad) y `RF-04`/`RF-08`:** Al conectarse desde la red segura de sede de la plataforma CoffeeCol, registra la IP de referencia del ambiente; el canal `TLS 1.3` impide que el ítem de pedido y token JWT en tránsito sea interceptado por *sniffing* en la red local. |
| **2** | **`Nodo 2: Cliente Móvil (Smartphone del Cliente en Red WiFi del Tienda CoffeeCol)`** | - Navegador Móvil Estándar (Chrome Android / Safari iOS).<br>- Artefacto cliente: `ui-tienda-checkout.html` + `checkout-carrito.js` (*Mobile-First*, `< 50 KB`). | **`HTTPS sobre TCP/443 (TLS 1.3)`** hacia el Nodo 3 (`Servidor de Aplicación`), saliendo por el Punto de Acceso WiFi de la misma red segura de sede de la plataforma CoffeeCol (`HTTPS / API REST CoffeeCol`). | **Responde a `RNF-03` (Usabilidad Móvil) y `RNF-02` (Seguridad):** No requiere instalar APK ni app nativa; el uso obligatorio de `HTTPS/443` habilita el permiso seguro de interfaz de pago/checkout en navegadores móviles modernos (`getUserMedia`) y preserva la IP de red segura de sede local para validación antifraude. |
| **3** | **`Nodo 3: Servidor de Aplicación (Host Linux Ubuntu 24.04 LTS / Contenedor App)`** | - **Proxy Inverso Nginx 1.26:** certificado TLS, compresión gzip y propagación de cabecera `X-Real-IP`.<br>- **Entorno Gunicorn WSGI + Python 3.12 (4 workers):** paquete `coffeecol-ecommerce-app` con los componentes `InterfazWebMVC`, `ComponenteAutenticacionSeguridad`, `ComponenteCatalogoProductos`, `ComponenteCarritoCheckout`, `ComponentePedidosFidelizacion`, `ComponenteReportesAlertas` y `ComponentePersistenciaSQL`. | - Entrada externa: **`HTTPS TCP/443 (TLS 1.3)`** desde Nodos 1 y 2.<br>- Comunicación interna proxy → app: **`HTTP/WSGI TCP/8000 (loopback 127.0.0.1)`**.<br>- Salida hacia datos: **`Protocolo MySQL TCP/3306`** hacia el Nodo 4. | **Responde a `RNF-01` (Desempeño `<= 1,5 s` con 35 concurrentes) y `RNF-04` (Disponibilidad `99,5 %`):** Los 4 *workers* pre-cargados de Gunicorn junto al `MySQLConnectionPool` de 20 conexiones procesan las ráfagas de 30 a 35 transacciones de checkout simultáneas en `< 150 ms` sin bloqueo de I/O, con reinicio automático (`restart: always`) ante caídas. |
| **4** | **`Nodo 4: Servidor de Base de Datos (Motor Relacional en Red de Sede Privada)`** | - **Motor MySQL 8.0.**<br>- Artefacto de esquema: `B5-script-creacion.sql` (`esquema_coffeecol`, 11 tablas normalizadas en 3FN, índices y restricciones).<br>- Artefacto operativo: `backup-diario-cifrado.sh` (volcado automatizado `mysqldump` cifrado con AES-256). | **`Protocolo MySQL sobre TCP/3306`** aceptando conexiones **únicamente** desde la IP interna del Nodo 3 (red segura de sede privada de backend, sin puerto expuesto a Internet ni a la red WiFi de clientes compradores). | **Responde a `RNF-02` (Confidencialidad/Integridad) y `RNF-04` (Disponibilidad y Respaldo):** El aislamiento del puerto `3306` en red privada impide cualquier conexión directa desde dispositivos de clientes compradores a la base de datos; el agente de respaldo diario garantiza `RPO <= 24 h` y `RTO <= 2 h`. |
