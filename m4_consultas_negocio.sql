use ventas_tech_db;
--PRE-ENTREGA M4
select * from ventas
-------------------------------------------------
--Consulta 1 — Resumen ejecutivo mensual 
--VENTAS MENSUALES
select
month(fecha_venta) as mes,
sum(cantidad*precio_unitario) as total_facturado
from ventas
group by month(fecha_venta)
--TOTAL DE VENTAS
select month(fecha_venta) as mes,
COUNT(id_venta) as total_ventas
FROM ventas
group by month (fecha_venta)
--TICKET PROMEDIO
select 
avg(cantidad*precio_unitario) as ticket_promedio
from ventas
group by month(fecha_venta)
--este KPI no me dice mucho sin contexto, pero ayudará a contextualizar el resto de las consultas
-------------------------------------------------
--Consulta 2 — Ranking de productos 
SELECT TOP 5
id_producto, sum(cantidad) as cantidad_vendidas, sum(cantidad*precio_unitario) as total_generado
from ventas
group by id_producto
order by (sum(cantidad*precio_unitario)) desc
--El producto 1 es de los que menos ventas tiene, pero que más genero
--el producto 2 es por lejos el que mas se rotó, pero genera menos
--En general, es grande la dependencia del producto 1
-------------------------------------------------
--Consulta 3 — Clientes recurrentes
select
id_cliente,
COUNT(*) as total_pedidos,
sum(cantidad*precio_unitario) as total_gastado
from ventas
group by id_cliente
having count(*)>1
--Todos los clientes hicieron 2 compras
--El cliente 1 es el que más gastó
--el cliente 2 es el que menos gastó
-------------------------------------------------
--Consulta 4 — Productos por encima/por debajo del promedio
WITH FacturacionProducto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)

SELECT
id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (
            SELECT AVG(total_facturado)
            FROM FacturacionProducto
        )
        THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM FacturacionProducto
ORDER BY total_facturado DESC;

-- Solo 2 de 6 productos estan por encima del promedio
--Esto sigue mostrando la dependencia del producto 1
-- los 4 productos que quedan por debajo, lo hacen por bastante y son parejos