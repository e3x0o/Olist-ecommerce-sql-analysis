-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 04: entregas atrasadas y satisfacción del cliente
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Responde: los pedidos que llegan después de la fecha estimada reciben peores notas?
-- Compara pedidos entregados a tiempo contra atrasados, respecto a la fecha prometida
-- al cliente, y mide la nota promedio de cada grupo.
-- Como 547 pedidos tienen más de una reseña, primero se promedia la nota por pedido
-- para que ningún pedido pese más que otro.
-- Se consideran solo pedidos entregados con fecha de entrega registrada.

SELECT
  CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
       THEN 'Atrasado' ELSE 'A tiempo' END AS entrega,
  COUNT(*) AS pedidos,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS porcentaje,
  ROUND(AVG(r.nota), 2) AS nota_promedio
FROM orders o
JOIN (
  SELECT order_id, AVG(review_score) AS nota
  FROM order_reviews
  GROUP BY order_id
) r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1;

-- RESULTADOS
--   A tiempo:  88163 pedidos (92.0%)  nota promedio 4.29
--   Atrasado:   7661 pedidos (8.0%)   nota promedio 2.57
--
-- CONCLUSIÓN
-- Los pedidos atrasados reciben una nota 1.72 puntos más baja que los entregados a tiempo.
-- Solo el 8% de los pedidos llega tarde, pero ese grupo deteriora mucho la satisfacción.
-- Es una asociación, no prueba por sí sola una causa única: pueden influir otros factores.
