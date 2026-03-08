# Módulo 5 - Bases de Datos Relacionales 🐘

Este proyecto contiene el diseño e implementación de una base de datos relacional para un modelo de negocio de **E-commerce básico**. Incluye el modelo Entidad-Relación (ER) y un script SQL con la creación de tablas (DDL), poblado de datos (DML) y diversas consultas para responder a requerimientos específicos.

---

## 🏗️ Modelo Entidad-Relación (ER)

El siguiente diagrama ilustra la estructura de la base de datos relacional.

![Diagrama ER](er/_m5_bd_relacionales_.png)

---

## 🗄️ Esquema de la Base de Datos

La base de datos consta de las siguientes tablas, diseñadas para mantener la integridad referencial:

- **`usuarios`**: Almacena la información de los clientes (nombre, email).
- **`productos`**: Catálogo de productos disponibles para la venta (nombre, precio base, estado).
- **`inventario`**: Mantiene el control de existencias. Tiene una relación 1 a 1 con la tabla `productos` y una restricción para evitar stock negativo.
- **`ordenes`**: Registra la cabecera de las compras realizadas por los usuarios, incluyendo la fecha y el total.
- **`orden_items`**: Detalle de cada orden, enlazando productos con su respectiva cantidad y precio unitario al momento de la compra.

---

## 🚀 Uso e Instalación

### Requisitos Previos
- Tener instalado **PostgreSQL** o utilizar una plataforma como pgAdmin / DBeaver.

### Ejecutar el Script
1. Crea una nueva base de datos en tu servidor PostgreSQL (por ejemplo: `ecommerce_db`).
2. Abre la base de datos recién creada y ejecuta el contenido del script localizado en: `sql/script.sql`.
   Puedes usar el comando psql:
   ```bash
   psql -U tu_usuario -d ecommerce_db -f sql/script.sql
   ```
   **Nota Importante para usuarios de pgAdmin:** 
   Al ejecutar el script desde pgAdmin, asegúrate de presionar el botón de "Ejecutar" (`F5`) **sin tener ningún texto seleccionado** en el editor de código. Si hay una porción de código resaltada en azul, pgAdmin solo ejecutará esa parte ocasionando errores de sintaxis (como transacciones abortadas o fragmentos `WITH` incompletos).
3. El script creará automáticamente las tablas, poblará los datos de ejemplo y puedes proceder a ejecutar o revisar las consultas finales ubicadas en la parte inferior del archivo.

---

## 🔍 Consultas Destacadas (Queries)

En la sección final de `sql/script.sql` encontrarás sentencias diseñadas para cumplir con los casos de uso:

1. **Oferta verano**: Un `UPDATE` que rebaja en 20% el precio base de todos los productos de forma permanente en la tabla.
2. **Stock crítico**: Identificación de productos que tienen 5 o menos unidades en inventario mediante un `JOIN` entre `productos` e `inventario`.
3. **Simular Compra**: Una transacción que incluye la creación de una orden, inserción dinámica de múltiples items y el cálculo final del total aplicando un recargo por IVA (19%), todo empaquetado y seguro para evitar datos huérfanos.
4. **Ventas Diciembre 2022**: Cálculo del `total_neto` y `total_con_iva` de todas las órdenes despachadas en dicho mes.
5. **Mejor Cliente**: Determinación del usuario con más compras efectuadas durante el año 2022 usando subconsultas (CTEs), exponiendo su nombre, email y el total de órdenes generadas.