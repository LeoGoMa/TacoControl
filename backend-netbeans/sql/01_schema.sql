CREATE TABLE IF NOT EXISTS meats (
  id UUID PRIMARY KEY,
  name VARCHAR(40) NOT NULL UNIQUE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY,
  name VARCHAR(40) NOT NULL UNIQUE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE TABLE IF NOT EXISTS dishes (
  id UUID PRIMARY KEY,
  product_id UUID NOT NULL REFERENCES products(id),
  meat_id UUID NOT NULL REFERENCES meats(id),
  price_cents INTEGER NOT NULL CHECK (price_cents > 0),
  UNIQUE (product_id, meat_id)
);
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY,
  customer_name VARCHAR(60),
  status VARCHAR(10) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','delivered')),
  total_cents INTEGER NOT NULL CHECK (total_cents >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  delivered_at TIMESTAMPTZ,
  CHECK ((status = 'delivered') = (delivered_at IS NOT NULL))
);
CREATE TABLE IF NOT EXISTS order_items (
  id UUID PRIMARY KEY,
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  dish_id UUID NOT NULL REFERENCES dishes(id),
  dish_name_snapshot VARCHAR(90) NOT NULL,
  unit_price_cents INTEGER NOT NULL CHECK (unit_price_cents > 0),
  quantity INTEGER NOT NULL CHECK (quantity BETWEEN 1 AND 99),
  line_total_cents INTEGER NOT NULL CHECK (line_total_cents >= 0)
);
CREATE INDEX IF NOT EXISTS idx_orders_delivered_at ON orders(delivered_at);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_dishes_meat_id ON dishes(meat_id);
CREATE INDEX IF NOT EXISTS idx_dishes_product_id ON dishes(product_id);
