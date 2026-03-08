-- ==============================================================================
-- DDL: CREACIÓN DE TABLAS (CREATE TABLE)
-- ==============================================================================

-- Eliminar tablas si ya existen en la base de datos (para evitar conflictos)
DROP TABLE IF EXISTS orden_items CASCADE;
DROP TABLE IF EXISTS ordenes CASCADE;
DROP TABLE IF EXISTS inventario CASCADE;
DROP TABLE IF EXISTS productos CASCADE;
DROP TABLE IF EXISTS usuarios CASCADE;

-- Tabla usuarios 
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY, 
    nombre TEXT NOT NULL, 
    email TEXT UNIQUE, 
    creado_en TIMESTAMP DEFAULT now()
);

-- Tabla productos 
CREATE TABLE productos (
    id_producto SERIAL PRIMARY KEY, 
    nombre TEXT NOT NULL,
    precio NUMERIC(10,2) NOT NULL, 
    activo BOOLEAN DEFAULT TRUE 
);

-- Tabla inventario (Relación 1:1 con productos) 
CREATE TABLE inventario (
    id_producto INT PRIMARY KEY,
    stock INT CHECK(stock >= 0),
    CONSTRAINT fk_inventario_producto FOREIGN KEY (id_producto) REFERENCES productos(id_producto) ON DELETE CASCADE
);

-- Tabla ordenes 
CREATE TABLE ordenes (
    id_orden SERIAL PRIMARY KEY, 
    id_usuario INT REFERENCES usuarios(id_usuario) ON DELETE RESTRICT, 
    fecha DATE NOT NULL, 
    total NUMERIC(12,2) 
);

-- Tabla orden_items 
CREATE TABLE orden_items (
    id_item SERIAL PRIMARY KEY, 
    id_orden INT REFERENCES ordenes(id_orden) ON DELETE CASCADE, 
    id_producto INT REFERENCES productos(id_producto), 
    cantidad INT CHECK(cantidad > 0), 
    precio_unitario NUMERIC(10,2) 
);

-- Índices recomendados
CREATE INDEX idx_ordenes_fecha ON ordenes(fecha);
CREATE INDEX idx_ordenes_usuario ON ordenes(id_usuario);


-- ==============================================================================
-- DML: POBLAMIENTO DE DATOS (INSERT)
-- ==============================================================================
/* datos de ejemplo */

INSERT INTO usuarios (nombre, email) VALUES
('Juan Pérez', 'juan@email.com'),
('María Gómez', 'maria@email.com'),
('Carlos López', 'carlos@email.com'),
('Ana Silva', 'ana@email.com'),
('Pedro Díaz', 'pedro@email.com');

INSERT INTO productos (nombre, precio) VALUES
('Laptop Pro', 1000.00),
('Mouse Inalámbrico', 25.00),
('Teclado Mecánico', 80.00),
('Monitor 24"', 150.00),
('Audífonos Bluetooth', 60.00);

INSERT INTO inventario (id_producto, stock) VALUES
(1, 10),
(2, 3),   -- Stock crítico
(3, 15),
(4, 5),   -- Stock crítico
(5, 20);

-- Órdenes (Incluyendo diciembre 2022 para los reportes)
INSERT INTO ordenes (id_usuario, fecha, total) VALUES
(1, '2022-12-02', 125.00),
(1, '2022-12-15', 60.00),
(3, '2022-12-20', 25.00),
(2, '2022-06-10', 1000.00),
(4, '2022-11-05', 150.00);

-- Ítems de las órdenes
INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 1000.00),
(1, 2, 1, 25.00),
(2, 5, 1, 60.00),
(3, 2, 1, 25.00),
(4, 1, 1, 1000.00),
(5, 4, 1, 150.00);


-- ==============================================================================
-- CONSULTAS REQUERIDAS (QUERIES)
-- ==============================================================================

-- 1. Oferta verano: actualizar precio –20% 
UPDATE productos 
SET precio = ROUND(precio * 0.80, 2); 

-- 2. Stock crítico (<= 5 unidades) 
SELECT p.id_producto, p.nombre, i.stock 
FROM inventario i 
JOIN productos p USING (id_producto) 
WHERE i.stock <= 5; 

-- 3. Simular compra (al menos 3 productos): calcular subtotal, agregar IVA y mostrar total
-- Para asegurar la integridad, usamos un bloque de transacción
BEGIN;

-- Paso 3.1: Crear la orden y devolver el id
-- Insertamos una nueva orden y usamos un CTE (Common Table Expression) con RETURNING
WITH nueva_orden AS (
    INSERT INTO ordenes (id_usuario, fecha) 
    VALUES (5, '2022-12-28') 
    RETURNING id_orden
),
-- Paso 3.2: Insertar ítems asociados a esta nueva orden
nuevos_items AS (
    INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) 
    SELECT id_orden, 2, 2, 20.00 FROM nueva_orden UNION ALL
    SELECT id_orden, 3, 1, 64.00 FROM nueva_orden UNION ALL
    SELECT id_orden, 5, 1, 48.00 FROM nueva_orden
    RETURNING id_orden, (cantidad * precio_unitario) AS subtotal_item
),
-- Paso 3.3: Calcular el total con IVA y actualizar la orden maestra
totales AS (
    SELECT 
        id_orden, 
        SUM(subtotal_item) AS subtotal,
        ROUND(SUM(subtotal_item) * 1.19, 2) AS total_con_iva
    FROM nuevos_items
    GROUP BY id_orden
)
-- Actualizamos la tabla ordenes con el total calculado
UPDATE ordenes o
SET total = t.total_con_iva
FROM totales t
WHERE o.id_orden = t.id_orden;

COMMIT;

-- Mostrar el resultado de la orden recién ingresada (opcional para verificar)
SELECT o.id_orden, o.fecha, o.total AS total_con_iva
FROM ordenes o
WHERE o.id_usuario = 5 AND o.fecha = '2022-12-28' 
ORDER BY o.id_orden DESC LIMIT 1;


-- 4. Total de ventas diciembre 2022
SELECT 
    SUM(oi.cantidad * oi.precio_unitario) AS total_neto,
    ROUND(SUM(oi.cantidad * oi.precio_unitario) * 1.19, 2) AS total_con_iva
FROM ordenes o 
JOIN orden_items oi ON oi.id_orden = o.id_orden 
WHERE o.fecha BETWEEN '2022-12-01' AND '2022-12-31';


-- 5. Comportamiento del usuario con más compras (2022)
WITH conteo_ordenes AS (
    SELECT id_usuario, COUNT(id_orden) AS total_ordenes
    FROM ordenes
    WHERE fecha BETWEEN '2022-01-01' AND '2022-12-31'
    GROUP BY id_usuario
)
SELECT u.id_usuario, u.nombre, u.email, co.total_ordenes
FROM usuarios u
JOIN conteo_ordenes co ON u.id_usuario = co.id_usuario
ORDER BY co.total_ordenes DESC
LIMIT 1;
