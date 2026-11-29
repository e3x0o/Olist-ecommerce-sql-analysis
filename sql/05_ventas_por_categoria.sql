-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 05: ventas por categoría de producto
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Responde: qué categorías generan más ingresos?
-- Criterios: solo pedidos entregados; ingresos = precio de los productos, sin flete;
-- nombres en inglés usando la tabla de traducción (LEFT JOIN y COALESCE para no perder
-- categorías sin traducción). El porcentaje se calcula contra el total de todas las categorías.

SELECT
  COALESCE(t.product_category_name_english, p.product_category_name, 'sin categoria') AS categoria,
  COUNT(DISTINCT i.order_id) AS pedidos,
  COUNT(*) AS unidades,
  ROUND(SUM(i.price), 2) AS ingresos,
  ROUND(100.0 * SUM(i.price) / SUM(SUM(i.price)) OVER (), 1) AS pct_ingresos
FROM order_items i
JOIN orders o ON i.order_id = o.order_id
JOIN products p ON i.product_id = p.product_id
LEFT JOIN product_category_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY ingresos DESC
LIMIT 10;

-- RESULTADOS (top 10 por ingresos)
--   health_beauty          8647 pedidos | 9465 unid.  | 1233131.72 | 9.3%
--   watches_gifts          5495 pedidos | 5859 unid.  | 1166176.98 | 8.8%
--   bed_bath_table         9272 pedidos | 10953 unid. | 1023434.76 | 7.7%
--   sports_leisure         7530 pedidos | 8431 unid.  |  954852.55 | 7.2%
--   computers_accessories  6530 pedidos | 7644 unid.  |  888724.61 | 6.7%
--   furniture_decor        6307 pedidos | 8160 unid.  |  711927.69 | 5.4%
--   housewares             5743 pedidos | 6795 unid.  |  615628.69 | 4.7%
--   cool_stuff             3559 pedidos | 3718 unid.  |  610204.10 | 4.6%
--   auto                   3810 pedidos | 4140 unid.  |  578966.65 | 4.4%
--   toys                   3804 pedidos | 4030 unid.  |  471286.48 | 3.6%
--
-- CONCLUSIÓN
-- Las 10 categorías principales concentran cerca del 62% de los ingresos.
-- Ordenar por pedidos o por ingresos cuenta historias distintas: bed_bath_table lidera en
-- pedidos y unidades pero es tercera en ingresos (productos de menor precio, unos 93 por unidad),
-- mientras watches_gifts es segunda en ingresos con menos pedidos (unos 199 por unidad).
-- Los precios por unidad son aproximados (ingresos divididos entre unidades).
