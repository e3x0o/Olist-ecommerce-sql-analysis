-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 07: recompra de clientes
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Responde: cuántos clientes vuelven a comprar?
-- Importante: customer_id cambia en cada pedido, por eso se agrupa por customer_unique_id,
-- que identifica a la persona real.
-- Se consideran solo pedidos entregados.

WITH compras AS (
  SELECT c.customer_unique_id,
         COUNT(DISTINCT o.order_id) AS pedidos
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY 1
)
SELECT
  CASE WHEN pedidos = 1 THEN '1 pedido'
       WHEN pedidos = 2 THEN '2 pedidos'
       ELSE '3 o mas pedidos' END AS grupo,
  COUNT(*) AS clientes,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS porcentaje
FROM compras
GROUP BY 1
ORDER BY 1;

-- RESULTADOS (93358 clientes únicos)
--   1 pedido:          90557 clientes (97.0%)
--   2 pedidos:          2573 clientes (2.8%)
--   3 o más pedidos:     228 clientes (0.2%)
--
-- CONCLUSIÓN
-- Solo cerca del 3% de los clientes compra más de una vez: la retención es baja y el negocio
-- depende de captar clientes nuevos. Matices: el dataset cubre unos dos años, un periodo corto
-- para medir recompra, y Olist vende a través de otras tiendas, por lo que parte de la
-- recompra puede ocurrir fuera de lo que el dataset registra.
