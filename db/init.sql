
-- ShopLite database initialization
-- Executed when PostgreSQL initializes a fresh data volume.

-- 1. Products table
CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

-- 2. Stock table
CREATE TABLE IF NOT EXISTS stock (
    product_id INTEGER PRIMARY KEY
        REFERENCES products(id),
    quantity INTEGER NOT NULL CHECK (quantity >= 0)
);

-- 3. Orders table
CREATE TABLE IF NOT EXISTS orders (
    id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL
        REFERENCES products(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    total NUMERIC(10, 2) NOT NULL CHECK (total >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 4. Initial products
INSERT INTO products (name, price) VALUES
    ('Keyboard', 4500),
    ('Mouse', 1800),
    ('Monitor', 32000);

-- 5. Initial stock
INSERT INTO stock (product_id, quantity) VALUES
    (1, 20),
    (2, 50),
    (3, 5);
