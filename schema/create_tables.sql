CREATE TABLE IF NOT EXISTS customers (
    customer_id VARCHAR PRIMARY KEY,
    gender VARCHAR,
    age INTEGER,
    segment VARCHAR
);

CREATE TABLE IF NOT EXISTS products (
    product_id VARCHAR PRIMARY KEY,
    category VARCHAR,
    unit_price DOUBLE
);

CREATE TABLE IF NOT EXISTS stores (
    store_id VARCHAR PRIMARY KEY,
    shopping_mall VARCHAR,
    city VARCHAR
);

CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR PRIMARY KEY,
    customer_id VARCHAR REFERENCES customers(customer_id),
    product_id VARCHAR REFERENCES products(product_id),
    store_id VARCHAR REFERENCES stores(store_id),
    order_date DATE,
    quantity INTEGER,
    payment_method VARCHAR
);
