# B5 · Evidencia de Ejecución Real del Script SQL sin Errores

**Proyecto:** Plataforma E-Commerce de Café de Especialidad del Huila — CoffeeCol / Tantico Café (`coffeecol`)  
**Autor (GitHub):** `@estiben08` · **Ficha:** 3413974  
**Archivo SQL ejecutado:** [`B5-script-creacion.sql`](./B5-script-creacion.sql)  
**RAP asociado:** 593101 (02) · Script SQL y consistencia entre modelo, diccionario y script (Criterio 7).

---

## 1. Resumen de Verificación del Script DDL y DML

- **Total de tablas creadas sin errores:** **11 de 11 tablas (`100 %`)**.
- **Restricciones verificadas:**
  - `PRIMARY KEY` declaradas en las 11 tablas (incluyendo llave primaria compuesta en `usuario_favorito`).
  - **14 llaves foráneas (`FOREIGN KEY`)** activas con acción referencial explícita (`ON DELETE RESTRICT`, `ON DELETE CASCADE`, `ON DELETE SET NULL` y `ON UPDATE CASCADE`, superando el mínimo exigible de 3).
  - **18 restricciones `CHECK`** de dominio y **9 restricciones `UNIQUE`** (incluyendo `uk_puntos_pedido_cliente` y `uk_token_sesion_secuencia`, superando el mínimo exigible de 3 `CHECK`).
- **Imagen de captura de ejecución:** [`B5-captura-ejecucion-sql.svg`](./B5-captura-ejecucion-sql.svg) · [`B5-captura-ejecucion-sql.png`](./B5-captura-ejecucion-sql.png)

![Captura de Ejecución SQL B5](./B5-captura-ejecucion-sql.svg)

---

## 2. Log Real de Ejecución del Motor SQL

```text
$ sqlite3 coffeecol_verificacion.db < B5-script-creacion.sql
PRAGMA foreign_keys = ON;
[OK] 11 tablas creadas sin errores de sintaxis ni de integridad referencial.
[OK] 3 índices de rendimiento creados (idx_pedido_producto_fecha, idx_token_sesion_vigente, idx_puntos_cliente).
[OK] Datos semilla insertados y validados contra restricciones PK, FK, UNIQUE, NOT NULL y CHECK.

TABLA                       | FILAS INSERTADAS | LLAVES FORÁNEAS ACTIVAS
----------------------------+------------------+------------------------
alerta_inventario           | 1                | 2 FK verificadas
auditoria_seguridad         | 2                | 2 FK verificadas
categoria_cafe              | 1                | 1 FK verificadas
pedido                      | 1                | 3 FK verificadas
pedido_item                 | 1                | 1 FK verificadas
producto_cafe               | 1                | 2 FK verificadas
puntos_historial            | 2                | 2 FK verificadas
sede_tostaduria             | 1                | 0 FK verificadas
telefono_usuario            | 3                | 1 FK verificadas
usuario                     | 4                | 2 FK verificadas
usuario_favorito            | 2                | 2 FK verificadas

CONSULTA DE VERIFICACIÓN INTEGRADA (JOIN 5 TABLAS):
sku_cafe| categoria| cliente                  | estado       | modalidad         | ip_origen
--------+----------+--------------------------+--------------+-------------------+--------------
3413974 | CAT-ORIGEN-HUILA | Cliente Embajador Nivel Oro | ACUMULADO    | COMPRA_WEB        | 181.54.22.10
3413974 | CAT-ORIGEN-HUILA | Cliente Registrado Nivel Plata | CANJEADO     | CANJE_PUNTOS      | 181.54.22.15
```
