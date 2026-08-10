-- Sample schema for StratOps SQL practice
-- Compatible with Postgres / DuckDB / SQLite (minor date tweaks may be needed)

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS support_tickets;
DROP TABLE IF EXISTS sales_reps;
DROP TABLE IF EXISTS opportunities;

CREATE TABLE customers (
  customer_id   INTEGER PRIMARY KEY,
  signup_date   DATE NOT NULL,
  channel       TEXT NOT NULL,  -- seo, direct, google_cpc, meta_cpc, referral
  country       TEXT NOT NULL,
  is_test       BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE products (
  product_id    INTEGER PRIMARY KEY,
  category      TEXT NOT NULL,
  product_name  TEXT NOT NULL
);

CREATE TABLE orders (
  order_id      INTEGER PRIMARY KEY,
  customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
  order_date    DATE NOT NULL,
  status        TEXT NOT NULL,  -- paid, refunded, canceled
  revenue       DECIMAL(12,2) NOT NULL
);

CREATE TABLE order_items (
  order_item_id INTEGER PRIMARY KEY,
  order_id      INTEGER NOT NULL REFERENCES orders(order_id),
  product_id    INTEGER NOT NULL REFERENCES products(product_id),
  quantity      INTEGER NOT NULL,
  item_revenue  DECIMAL(12,2) NOT NULL
);

CREATE TABLE events (
  event_id      INTEGER PRIMARY KEY,
  customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
  event_name    TEXT NOT NULL,  -- signup, activate, view_pricing, purchase
  event_at      TIMESTAMP NOT NULL
);

CREATE TABLE sales_reps (
  rep_id        INTEGER PRIMARY KEY,
  rep_name      TEXT NOT NULL,
  region        TEXT NOT NULL,
  quota_q1      DECIMAL(12,2) NOT NULL
);

CREATE TABLE opportunities (
  opp_id        INTEGER PRIMARY KEY,
  rep_id        INTEGER NOT NULL REFERENCES sales_reps(rep_id),
  stage         TEXT NOT NULL,  -- pipeline, closed_won, closed_lost
  amount        DECIMAL(12,2) NOT NULL,
  close_date    DATE
);

CREATE TABLE support_tickets (
  ticket_id     INTEGER PRIMARY KEY,
  customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
  created_at    DATE NOT NULL,
  resolved_at   DATE,           -- NULL if still open
  priority      TEXT NOT NULL   -- low, medium, high
);

-- Minimal seed data (extend as you practice)
INSERT INTO customers (customer_id, signup_date, channel, country, is_test) VALUES
  (1, '2024-01-05', 'seo',        'US', FALSE),
  (2, '2024-01-12', 'google_cpc', 'US', FALSE),
  (3, '2024-02-03', 'direct',     'UK', FALSE),
  (4, '2024-02-20', 'meta_cpc',   'US', FALSE),
  (5, '2024-03-01', 'referral',   'CA', FALSE),
  (6, '2024-03-15', 'seo',        'US', FALSE),
  (7, '2024-01-08', 'google_cpc', 'US', TRUE),
  (8, '2024-04-02', 'direct',     'US', FALSE),
  (9, '2024-04-18', 'seo',        'UK', FALSE),
  (10,'2024-05-01', 'meta_cpc',   'US', FALSE);

INSERT INTO products (product_id, category, product_name) VALUES
  (1, 'Core',    'Starter Plan'),
  (2, 'Core',    'Pro Plan'),
  (3, 'Add-on',  'Analytics Pack'),
  (4, 'Add-on',  'SSO');

INSERT INTO orders (order_id, customer_id, order_date, status, revenue) VALUES
  (101, 1, '2024-01-20', 'paid',     100.00),
  (102, 1, '2024-02-18', 'paid',     120.00),
  (103, 2, '2024-01-25', 'paid',     200.00),
  (104, 2, '2024-03-01', 'refunded', 200.00),
  (105, 3, '2024-02-10', 'paid',      80.00),
  (106, 4, '2024-02-28', 'paid',     150.00),
  (107, 4, '2024-03-15', 'paid',     150.00),
  (108, 5, '2024-03-20', 'paid',      90.00),
  (109, 6, '2024-04-01', 'canceled', 110.00),
  (110, 6, '2024-04-12', 'paid',     110.00),
  (111, 8, '2024-04-20', 'paid',     300.00),
  (112, 1, '2024-05-02', 'paid',     130.00),
  (113, 9, '2024-05-05', 'paid',      95.00),
  (114, 10,'2024-05-10', 'paid',     220.00),
  (115, 3, '2024-05-22', 'paid',      80.00);

INSERT INTO order_items (order_item_id, order_id, product_id, quantity, item_revenue) VALUES
  (1, 101, 1, 1, 100.00),
  (2, 102, 1, 1, 100.00),
  (3, 102, 3, 1,  20.00),
  (4, 103, 2, 1, 200.00),
  (5, 105, 1, 1,  80.00),
  (6, 106, 2, 1, 150.00),
  (7, 107, 2, 1, 150.00),
  (8, 108, 1, 1,  90.00),
  (9, 110, 1, 1, 110.00),
  (10,111, 2, 1, 250.00),
  (11,111, 4, 1,  50.00),
  (12,112, 1, 1, 100.00),
  (13,112, 3, 1,  30.00),
  (14,113, 1, 1,  95.00),
  (15,114, 2, 1, 220.00),
  (16,115, 1, 1,  80.00);

INSERT INTO events (event_id, customer_id, event_name, event_at) VALUES
  (1, 1, 'signup',        '2024-01-05 10:00:00'),
  (2, 1, 'activate',      '2024-01-06 11:00:00'),
  (3, 1, 'view_pricing',  '2024-01-10 09:00:00'),
  (4, 1, 'purchase',      '2024-01-20 15:00:00'),
  (5, 2, 'signup',        '2024-01-12 08:00:00'),
  (6, 2, 'activate',      '2024-01-20 08:00:00'),
  (7, 2, 'purchase',      '2024-01-25 12:00:00'),
  (8, 3, 'signup',        '2024-02-03 10:00:00'),
  (9, 3, 'activate',      '2024-02-03 18:00:00'),
  (10,3, 'purchase',      '2024-02-10 10:00:00'),
  (11,4, 'signup',        '2024-02-20 10:00:00'),
  (12,4, 'view_pricing',  '2024-02-21 10:00:00'),
  (13,4, 'purchase',      '2024-02-28 10:00:00'),
  (14,5, 'signup',        '2024-03-01 10:00:00'),
  (15,5, 'activate',      '2024-03-02 10:00:00'),
  (16,5, 'purchase',      '2024-03-20 10:00:00'),
  (17,6, 'signup',        '2024-03-15 10:00:00'),
  (18,6, 'activate',      '2024-03-16 10:00:00'),
  (19,8, 'signup',        '2024-04-02 10:00:00'),
  (20,8, 'activate',      '2024-04-02 12:00:00'),
  (21,8, 'purchase',      '2024-04-20 10:00:00'),
  (22,9, 'signup',        '2024-04-18 10:00:00'),
  (23,9, 'purchase',      '2024-05-05 10:00:00'),
  (24,10,'signup',        '2024-05-01 10:00:00'),
  (25,10,'activate',      '2024-05-01 15:00:00'),
  (26,10,'purchase',      '2024-05-10 10:00:00');

INSERT INTO sales_reps (rep_id, rep_name, region, quota_q1) VALUES
  (1, 'Alex',  'West',  50000),
  (2, 'Blake', 'East',  60000),
  (3, 'Casey', 'West',  45000);

INSERT INTO opportunities (opp_id, rep_id, stage, amount, close_date) VALUES
  (1, 1, 'closed_won',  20000, '2024-01-15'),
  (2, 1, 'closed_won',  15000, '2024-02-20'),
  (3, 1, 'closed_lost', 30000, '2024-03-01'),
  (4, 2, 'closed_won',  40000, '2024-01-28'),
  (5, 2, 'pipeline',    25000, NULL),
  (6, 3, 'closed_won',  10000, '2024-02-05'),
  (7, 3, 'closed_won',  12000, '2024-03-18'),
  (8, 3, 'closed_lost',  8000, '2024-03-22');

INSERT INTO support_tickets (ticket_id, customer_id, created_at, resolved_at, priority) VALUES
  (1, 1, '2024-02-01', '2024-02-03', 'low'),
  (2, 2, '2024-02-10', '2024-02-12', 'high'),
  (3, 2, '2024-03-01', NULL,         'medium'),
  (4, 4, '2024-03-05', '2024-03-06', 'high'),
  (5, 5, '2024-04-01', '2024-04-09', 'low'),
  (6, 8, '2024-04-15', NULL,         'high'),
  (7, 9, '2024-05-01', '2024-05-02', 'medium');
