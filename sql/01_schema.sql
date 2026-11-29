-- Autor: Milovan Caniullan (https://github.com/e3x0o)
-- =====================================================================
-- ARCHIVO 01: creación de las tablas
-- Proyecto: análisis de un e-commerce con SQL (PostgreSQL)
-- Datos: Brazilian E-Commerce Public Dataset by Olist (Kaggle)
-- Los CSV originales no se incluyen en el repositorio, se descargan desde Kaggle.
-- =====================================================================
--
-- PARA QUÉ SIRVE
-- Define las 9 tablas donde se cargan los CSV: clientes, vendedores, productos,
-- pedidos, ítems de pedido, pagos, reseñas, geolocalización y traducción de categorías.
-- Cada columna tiene su tipo de dato, y las tablas con identificador único llevan llave primaria.
-- Las conexiones entre tablas (llaves foráneas) se agregan después, en el archivo 02,
-- una vez cargados y revisados los datos.

CREATE TABLE customers (
    customer_id              VARCHAR(32) PRIMARY KEY,
    customer_unique_id       VARCHAR(32),
    customer_zip_code_prefix INTEGER,
    customer_city            TEXT,
    customer_state           CHAR(2)
);

CREATE TABLE sellers (
    seller_id              VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city            TEXT,
    seller_state           CHAR(2)
);

CREATE TABLE products (
    product_id                 VARCHAR(32) PRIMARY KEY,
    product_category_name      TEXT,
    product_name_lenght        INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty         INTEGER,
    product_weight_g           INTEGER,
    product_length_cm          INTEGER,
    product_height_cm          INTEGER,
    product_width_cm           INTEGER
);

CREATE TABLE orders (
    order_id                      VARCHAR(32) PRIMARY KEY,
    customer_id                   VARCHAR(32),
    order_status                  TEXT,
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
    order_id            VARCHAR(32),
    order_item_id       INTEGER,
    product_id          VARCHAR(32),
    seller_id           VARCHAR(32),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id             VARCHAR(32),
    payment_sequential   INTEGER,
    payment_type         TEXT,
    payment_installments INTEGER,
    payment_value        NUMERIC(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

-- Sin llave primaria: en este dataset review_id se repite en algunas filas.
CREATE TABLE order_reviews (
    review_id               VARCHAR(32),
    order_id                VARCHAR(32),
    review_score            INTEGER,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat             DOUBLE PRECISION,
    geolocation_lng             DOUBLE PRECISION,
    geolocation_city            TEXT,
    geolocation_state           CHAR(2)
);

CREATE TABLE product_category_translation (
    product_category_name         TEXT PRIMARY KEY,
    product_category_name_english TEXT
);

-- RESULTADOS
-- Se crearon las 9 tablas. Tras cargar los CSV, el conteo de filas coincide con lo esperado:
--   customers 99441 | orders 99441 | order_items 112650 | order_payments 103886
--   order_reviews 99224 | products 32951 | sellers 3095
--   geolocation 1000163 | product_category_translation 71
--
-- CONCLUSIÓN
-- El esquema quedó listo y la carga fue completa, sin filas perdidas.
-- Un detalle de diseño: order_reviews no tiene llave primaria porque el review_id se repite,
-- algo típico de datos reales que conviene detectar antes de imponer restricciones.
