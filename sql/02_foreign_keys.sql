-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 02: conexiones entre tablas (llaves foráneas)
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Declara cómo se relacionan las tablas: un pedido pertenece a un cliente, un ítem pertenece
-- a un pedido, a un producto y a un vendedor, y los pagos y reseñas pertenecen a un pedido.
-- Con estas conexiones la base de datos impide referencias a registros que no existen.
-- Se agregan después de cargar los datos y de verificar que no hay referencias rotas.

ALTER TABLE orders
  ADD CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id);

ALTER TABLE order_items
  ADD CONSTRAINT fk_items_order   FOREIGN KEY (order_id)   REFERENCES orders (order_id),
  ADD CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products (product_id),
  ADD CONSTRAINT fk_items_seller  FOREIGN KEY (seller_id)  REFERENCES sellers (seller_id);

ALTER TABLE order_payments
  ADD CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders (order_id);

ALTER TABLE order_reviews
  ADD CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES orders (order_id);

-- Comprobación de que quedaron creadas (deben aparecer 6 filas):
-- SELECT conrelid::regclass AS tabla, conname AS conexion
-- FROM pg_constraint WHERE contype = 'f' ORDER BY 1, 2;

-- RESULTADOS
-- Antes de crear las conexiones se hicieron revisiones de calidad:
--   pedidos sin cliente: 0 | ítems sin pedido: 0 | ítems sin producto: 0 | ítems sin vendedor: 0
--   entregas con fecha anterior a la compra: 0
-- Las 6 conexiones se crearon correctamente.
--
-- CONCLUSIÓN
-- Los datos son consistentes entre tablas, sin referencias rotas, por lo que el modelo
-- relacional quedó completo y las consultas con JOIN son confiables.
