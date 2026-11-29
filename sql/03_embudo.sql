-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 03: embudo de pedidos
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Responde: de todos los pedidos creados, cuántos llegan a cada etapa del proceso?
-- Sirve para detectar en qué paso se pierden más pedidos.
-- Cada etapa cuenta los pedidos que tienen registrada la fecha de ese hito.
-- Nota: la etapa de reseñas se mide aparte, porque existen pedidos reseñados que no figuran
-- como entregados (por eso puede superar el 100% de la etapa anterior).
-- Este dataset solo registra pedidos ya realizados, no visitas ni carritos abandonados:
-- el embudo mide fugas posteriores a la compra.

WITH etapas AS (
  SELECT 1 AS orden, '1. Creado' AS etapa, COUNT(*) AS pedidos FROM orders
  UNION ALL SELECT 2, '2. Aprobado', COUNT(order_approved_at) FROM orders
  UNION ALL SELECT 3, '3. Entregado al transportista', COUNT(order_delivered_carrier_date) FROM orders
  UNION ALL SELECT 4, '4. Entregado al cliente', COUNT(order_delivered_customer_date) FROM orders
  UNION ALL SELECT 5, '5. Con reseña', COUNT(DISTINCT order_id) FROM order_reviews
)
SELECT etapa,
       pedidos,
       ROUND(100.0 * pedidos / FIRST_VALUE(pedidos) OVER (ORDER BY orden), 1) AS pct_del_total,
       ROUND(100.0 * pedidos / LAG(pedidos) OVER (ORDER BY orden), 1) AS pct_de_etapa_anterior
FROM etapas
ORDER BY orden;

-- RESULTADOS
--   Creado                        99441  (100.0%)
--   Aprobado                      99281  (99.8%)
--   Entregado al transportista    97658  (98.2%)
--   Entregado al cliente          96476  (97.0%)
--   Con reseña                    98673  (99.2%)
-- Hallazgos de calidad: 8 pedidos figuran como delivered sin fecha de entrega y
-- 6 pedidos canceled tienen fecha de entrega.
--
-- CONCLUSIÓN
-- El embudo pierde muy poco: el 97% de los pedidos llega al cliente. La mayor fuga ocurre
-- entre la aprobación y el envío al transportista (1.6%, unos 1600 pedidos), asociada a
-- cancelaciones y productos no disponibles. El análisis mide fugas después de comprar.
