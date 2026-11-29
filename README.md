# Análisis de un e-commerce con SQL y Python (Olist)

Proyecto de análisis de datos sobre una tienda online brasileña: se carga el dataset público de Olist en PostgreSQL, se responden seis preguntas de negocio con SQL y se visualizan los resultados con Python.

**Autor:** Milovan Caniullan · [GitHub e3x0o](https://github.com/e3x0o)

## Problema

Una tienda online necesita entender qué pasa con sus pedidos después de la compra: dónde se pierden, si los atrasos afectan la satisfacción, qué categorías sostienen los ingresos, cómo evolucionan las ventas, si los clientes vuelven y cómo pagan.

## Datos

* **Fuente:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle).
* **Contenido:** unos 100 mil pedidos entre 2016 y 2018, con clientes, vendedores, productos, pagos y reseñas, repartidos en 9 archivos CSV.
* **Los CSV no se incluyen en este repositorio.** Se descargan desde Kaggle y se guardan en una carpeta `data/` (ver "Cómo reproducirlo").
* **Licencia de los datos:** revisa los términos vigentes en la página de Kaggle antes de reutilizarlos. Algunas referencias describen este dataset como CC BY-NC-SA 4.0 (uso no comercial, con atribución y compartiendo bajo la misma licencia). Los datos pertenecen a Olist.

## Preguntas y hallazgos

Todas las consultas están en la carpeta `sql`, cada una con su propósito, resultados y conclusión comentados. Salvo en el embudo, se consideran solo pedidos entregados. Los ingresos cuentan el precio de los productos, sin flete.

### 1. Embudo de pedidos (`sql/03_embudo.sql`)

![Embudo de pedidos](img/01_embudo.png)

El 97% de los pedidos llega al cliente. La mayor fuga ocurre entre la aprobación y el envío al transportista (1,6%, unos 1.600 pedidos). Este dataset solo registra pedidos ya realizados, así que el embudo mide fugas posteriores a la compra, no carritos abandonados.

### 2. Atrasos y satisfacción (`sql/04_atraso_vs_satisfaccion.sql`)

![Nota según puntualidad](img/02_atraso_vs_satisfaccion.png)

Los pedidos entregados después de la fecha estimada reciben una nota promedio de 2,57, contra 4,29 de los entregados a tiempo: 1,72 puntos menos. Solo el 8% de los pedidos llega tarde. Como algunos pedidos tienen varias reseñas, la nota se promedió primero por pedido. Es una asociación, no prueba por sí sola una causa única.

### 3. Ventas por categoría (`sql/05_ventas_por_categoria.sql`)

![Top 10 categorías](img/03_ventas_por_categoria.png)

Las 10 categorías principales concentran cerca del 62% de los ingresos. `bed_bath_table` lidera en pedidos y unidades, pero es tercera en ingresos por tener productos más baratos; `watches_gifts` es segunda en ingresos con bastantes menos pedidos.

### 4. Evolución mensual (`sql/06_ingresos_por_mes.sql`)

![Pedidos por mes](img/04_pedidos_por_mes.png)

La tienda creció durante 2017, tuvo su pico en noviembre de ese año (7.289 pedidos, efecto Black Friday) y se estabilizó en 2018 entre unos 6.000 y 7.000 pedidos mensuales. Los tres meses de 2016 se excluyen del gráfico porque tienen casi nada de datos.

### 5. Recompra de clientes (`sql/07_recompra_clientes.sql`)

![Recompra de clientes](img/05_recompra_clientes.png)

El 97% de los clientes compró una sola vez; solo cerca del 3% volvió. La retención es baja y el negocio depende de captar clientes nuevos. En este dataset `customer_id` cambia en cada pedido, por eso se cuenta por `customer_unique_id`.

### 6. Medios de pago (`sql/08_medios_de_pago.sql`)

![Medios de pago](img/06_medios_de_pago.png)

El 78,5% del dinero se paga con tarjeta de crédito y, en promedio, en 3,5 cuotas. El boleto bancario es el segundo medio, con el 18%. El monto de pagos incluye el flete, por eso no coincide con los ingresos de las consultas de ventas.

## Calidad de los datos

Antes de analizar se revisó la consistencia de los datos:

* Sin referencias rotas entre tablas (pedidos sin cliente, ítems sin pedido, producto o vendedor: 0 en todos los casos).
* Sin entregas con fecha anterior a la compra.
* 8 pedidos figuran como `delivered` sin fecha de entrega y 6 como `canceled` con fecha de entrega.
* 547 pedidos tienen más de una reseña, y `review_id` se repite en algunas filas, por eso la tabla de reseñas no lleva llave primaria.

## Estructura del repositorio

```
.
├── sql/
│   ├── 01_schema.sql                 creación de las tablas
│   ├── 02_foreign_keys.sql           conexiones entre tablas
│   ├── 03_embudo.sql
│   ├── 04_atraso_vs_satisfaccion.sql
│   ├── 05_ventas_por_categoria.sql
│   ├── 06_ingresos_por_mes.sql
│   ├── 07_recompra_clientes.sql
│   └── 08_medios_de_pago.sql
├── notebooks/
│   └── analisis_olist.ipynb          gráficos y hallazgos
├── img/                              gráficos generados por el notebook
├── requirements.txt
└── README.md
```

## Cómo reproducirlo

1. **Requisitos:** PostgreSQL (probado con la versión 19) y Python 3.
2. **Datos:** descarga el dataset desde Kaggle, extrae los 9 CSV en una carpeta `data/` dentro del proyecto.
3. **Base de datos:** crea una base llamada `olist`.
4. **Tablas:** ejecuta `sql/01_schema.sql` sobre esa base.
5. **Carga de datos:** desde pgAdmin (clic derecho en cada tabla, Import/Export Data, formato csv, con encabezado) o con `psql`, ejecutando desde la raíz del proyecto, una línea por tabla:

```
\copy customers FROM 'data/olist_customers_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy sellers FROM 'data/olist_sellers_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy products FROM 'data/olist_products_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy orders FROM 'data/olist_orders_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy order_items FROM 'data/olist_order_items_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy order_payments FROM 'data/olist_order_payments_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy order_reviews FROM 'data/olist_order_reviews_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy geolocation FROM 'data/olist_geolocation_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy product_category_translation FROM 'data/product_category_name_translation.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
```

6. **Verificación:** comprueba los conteos esperados: customers 99.441, orders 99.441, order_items 112.650, order_payments 103.886, order_reviews 99.224, products 32.951, sellers 3.095, geolocation 1.000.163 y product_category_translation 71.
7. **Conexiones:** ejecuta `sql/02_foreign_keys.sql`.
8. **Análisis:** ejecuta las consultas `03` a `08` o abre el notebook.
9. **Notebook:** instala las dependencias con `pip install -r requirements.txt`, abre `notebooks/analisis_olist.ipynb` (por ejemplo en VS Code) y ejecuta las celdas de arriba hacia abajo. La contraseña de PostgreSQL se pide al ejecutar la celda de conexión y no se guarda en el archivo.

## Herramientas

PostgreSQL, SQL (JOIN, CTE, funciones de ventana, agregaciones), Python (pandas, SQLAlchemy, matplotlib) y Jupyter en VS Code.

## Limitaciones

* El dataset cubre unos dos años y solo registra pedidos ya realizados, no visitas ni carritos.
* Los hallazgos son asociaciones, no relaciones de causa comprobadas.
* Olist vende a través de otras tiendas, por lo que parte de la recompra puede ocurrir fuera de lo que el dataset registra.

## Autor

Milovan Caniullan · [github.com/e3x0o](https://github.com/e3x0o)
