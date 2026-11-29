-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 06: evolución de pedidos e ingresos por mes
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Responde: la tienda crece mes a mes? Hay meses con picos de ventas?
-- Criterios: solo pedidos entregados; ingresos = precio de los productos, sin flete;
-- el mes se toma de la fecha de compra.

SELECT
  TO_CHAR(DATE_TRUNC('month', o.order_purchase_timestamp), 'YYYY-MM') AS mes,
  COUNT(DISTINCT o.order_id) AS pedidos,
  ROUND(SUM(i.price), 2) AS ingresos
FROM orders o
JOIN order_items i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY 1;

-- RESULTADOS (23 meses)
--   2016: solo 3 meses con casi nada de datos (1, 265 y 1 pedidos).
--   2017: de 750 pedidos en enero a 4478 en octubre; ingresos de unos 112 mil a unos 648 mil.
--   Noviembre de 2017: pico de 7289 pedidos e ingresos de 987765.37. Diciembre baja a 5513.
--   2018 (enero a agosto): entre unos 6000 y 7000 pedidos por mes, con ingresos mensuales
--   de 826437 a 977545.
--
-- CONCLUSIÓN
-- La tienda creció con fuerza durante 2017, tuvo su máximo en noviembre (efecto Black Friday)
-- y se estabilizó en 2018 sin crecimiento adicional. Entre enero de 2017 y enero de 2018 los
-- pedidos mensuales se multiplicaron por más de 9. Los meses de 2016 conviene excluirlos
-- al interpretar tendencias, porque el dataset recién comenzaba.
