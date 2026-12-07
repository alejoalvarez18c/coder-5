-- Base de datos: Ventas_Tech_DB
-- Motor: Microsoft SQL Server
-- Consultas del Módulo 5 sobre ventas, clientes, productos y categorías.
-- La columna ciudad de clientes se usa como dimensión geográfica.

USE [Ventas_Tech_DB];
GO

-- ============================================================
-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: enriquecer cada venta con cliente, producto, categoría y ciudad
-- para usarla como fuente de análisis en Power BI.
-- ============================================================
SELECT
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM dbo.ventas AS v
INNER JOIN dbo.clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN dbo.productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
GO
-- Hallazgo: las 10 ventas quedan asociadas a un cliente, producto y categoría.
-- La ciudad permite filtrar y comparar resultados por ubicación del cliente.

-- ============================================================
-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: identificar clientes registrados sin compras para orientar
-- las acciones de captación o seguimiento de CRM.
-- ============================================================
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM dbo.clientes AS c
LEFT JOIN dbo.ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.nombre;
GO
-- Hallazgo: aparecieron 0 clientes sin compras entre los 5 registrados.
-- En esta muestra CRM puede priorizar fidelización antes que reactivación.

-- ============================================================
-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: detectar artículos del catálogo sin movimiento para revisión
-- por parte del área de producto.
-- ============================================================
SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM dbo.productos AS p
LEFT JOIN dbo.ventas AS v
    ON p.id_producto = v.id_producto
LEFT JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto;
GO
-- Hallazgo: aparecieron 0 productos sin ventas entre los 6 del catálogo.
-- En esta muestra no hay artículos sin movimiento que requieran una acción correctiva.

-- ============================================================
-- Consulta 4: Consolidado por canal/grupo temporal (UNION ALL)
-- Propósito: comparar la facturación de los días 1-10 de marzo con la de
-- los días 11-31. 'canal' se genera como etiqueta fija; no es un canal real.
-- ============================================================
SELECT
    consolidado.canal,
    SUM(consolidado.total) AS total_canal
FROM (
    SELECT
        v.fecha_venta,
        CAST(v.cantidad * v.precio_unitario AS DECIMAL(18, 2)) AS total,
        CAST('Dias 1 a 10' AS VARCHAR(20)) AS canal
    FROM dbo.ventas AS v
    WHERE v.fecha_venta >= '20240301'
      AND v.fecha_venta < '20240311'

    UNION ALL

    SELECT
        v.fecha_venta,
        CAST(v.cantidad * v.precio_unitario AS DECIMAL(18, 2)) AS total,
        CAST('Dias 11 a 31' AS VARCHAR(20)) AS canal
    FROM dbo.ventas AS v
    WHERE v.fecha_venta >= '20240311'
      AND v.fecha_venta < '20240401'
) AS consolidado
GROUP BY consolidado.canal
ORDER BY consolidado.canal;
GO
-- Hallazgo: los días 1-10 generaron $3.620 y los días 11-31, $2.824;
-- el primer tramo facturó $796 más. La etiqueta compara períodos, no canales reales.
