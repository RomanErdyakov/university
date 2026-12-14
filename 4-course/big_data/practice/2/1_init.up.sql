BEGIN;

CREATE TABLE products (
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(255) NOT NULL,
    price      NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE orders (
    id         SERIAL PRIMARY KEY,
    status     VARCHAR(20) NOT NULL DEFAULT 'new'
               CHECK (status IN ('new', 'paid', 'shipped', 'done', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE order_items (
    id         SERIAL PRIMARY KEY,
    order_id   INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    price      NUMERIC(12,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE reviews (
   id SERIAL PRIMARY KEY,
   order_id   INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
   text VARCHAR(255) NOT NULL
);

CREATE TABLE sellers (
    id         SERIAL PRIMARY KEY,
    full_name  VARCHAR(200) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE accountants (
    id         SERIAL PRIMARY KEY,
    full_name  VARCHAR(200) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE orders_sellers (
    id         SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    seller_id  INTEGER NOT NULL REFERENCES sellers(id) ON DELETE CASCADE
);

CREATE TABLE products_receipts (
    id            SERIAL PRIMARY KEY,
    product_id    INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    accountant_id INTEGER NOT NULL REFERENCES accountants(id) ON DELETE RESTRICT,
    comment       TEXT
);


CREATE TABLE inventory_checks (
    id            SERIAL PRIMARY KEY,
    accountant_id INTEGER NOT NULL REFERENCES accountants(id) ON DELETE RESTRICT,
    product_id    INTEGER NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    expected_qty  INTEGER NOT NULL CHECK (expected_qty >= 0),
    actual_qty    INTEGER NOT NULL CHECK (actual_qty >= 0),
    comment       TEXT
);

INSERT INTO products (name, price, quantity) VALUES
    ('Футбольный мяч',        2500.00, 10),
    ('Кроссовки беговые',     7900.00, 5),
    ('Гантели 5 кг',          1500.00, 8),
    ('Скакалка',               450.00, 19),
    ('Велосипед горный',     32000.00, 13);
    
INSERT INTO orders (status) VALUES
    ('new'),
    ('paid'),
    ('shipped');

INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
    (1, 1, 2, 2500.00),
    (1, 4, 1,  450.00);

INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
    (2, 2, 1, 7900.00);

INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
    (3, 3, 1,  1500.00),
    (3, 5, 1, 32000.00);

INSERT INTO reviews (order_id, text) VALUES
    (2, 'Кроссовки удобные, размер в размер.'),
    (3, 'Велосипед отличный, гантели тоже норм.');

INSERT INTO sellers (full_name) VALUES
    ('Иванов Иван'),
    ('Петрова Анна'),
    ('Сидоров Олег');


INSERT INTO accountants (full_name) VALUES
    ('Кузнецова Мария'),
    ('Смирнов Дмитрий');

INSERT INTO products_receipts (product_id, accountant_id, comment) VALUES
    (2, 1, 'Кроссовки приняты, упаковка целая'),
    (3, 2, 'Велосипед и гантели приняты');

INSERT INTO inventory_checks (accountant_id, product_id, expected_qty, actual_qty, comment) VALUES
    (1, 1, 10, 10, 'Мячи — расхождений нет'),
    (1, 2,  5,  4, 'Кроссовки — не хватает 1 пары'),
    (2, 5,  2,  2, 'Велосипеды — всё на месте');
    
INSERT INTO orders_sellers (order_id, seller_id) VALUES
    (1, 1),  
    (2, 2),  
    (3, 2);
    
COMMIT;
