INSERT INTO products (id, name, price_cents, is_active) VALUES
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01', 'Pastor', 1800, TRUE),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02', 'Bistec', 2200, TRUE),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03', 'Suadero', 2000, TRUE)
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, price_cents = EXCLUDED.price_cents, is_active = EXCLUDED.is_active;
