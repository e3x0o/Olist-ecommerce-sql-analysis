-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 08: medios de pago
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Responde: cómo pagan los clientes y cuántas cuotas usan?
-- Criterios: solo pedidos entregados. El monto incluye el flete (los pagos cubren precio
-- más envío), por eso no coincide con los ingresos de las consultas de ventas.
-- Un pedido puede pagarse con más de un medio, así que la suma de pedidos por medio
-- supera el total de pedidos entregados (98659 contra 96478).

SELECT
  p.payment_type AS medio_pago,
  COUNT(DISTINCT p.order_id) AS pedidos,
  ROUND(SUM(p.payment_value), 2) AS monto,
  ROUND(100.0 * SUM(p.payment_value) / SUM(SUM(p.payment_value)) OVER (), 1) AS pct_monto,
  ROUND(AVG(p.payment_installments), 1) AS cuotas_promedio
FROM order_payments p
JOIN orders o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY monto DESC;

-- RESULTADOS
--   credit_card:  74304 pedidos | 12101094.88 | 78.5% | 3.5 cuotas
--   boleto:       19191 pedidos |  2769932.58 | 18.0% | 1.0 cuotas
--   voucher:       3679 pedidos |   343013.19 |  2.2% | 1.0 cuotas
--   debit_card:    1485 pedidos |   208421.12 |  1.4% | 1.0 cuotas
--
-- CONCLUSIÓN
-- Casi 8 de cada 10 unidades monetarias se pagan con tarjeta de crédito y, en promedio,
-- en 3.5 cuotas. El boleto bancario es el segundo medio, con el 18%. El voucher suele
-- usarse junto con otro medio y el débito es marginal.
