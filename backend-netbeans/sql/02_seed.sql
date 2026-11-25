INSERT INTO meats (id, name) VALUES
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01', 'Pastor'),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02', 'Bistec'),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03', 'Suadero')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;
INSERT INTO products (id, name) VALUES
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01', 'Taco'),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02', 'Volcán'),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03', 'Quesadilla'),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04', 'Gringa'),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05', 'Torta')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;
INSERT INTO dishes (id, product_id, meat_id, price_cents) VALUES
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01', 1800),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d02', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02', 2200),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d03', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03', 2000),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d04', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01', 3000),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d05', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02', 3400),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d06', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c02', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03', 3200),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d07', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01', 3500),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d08', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02', 4000),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d09', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c03', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03', 3800),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d10', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01', 4500),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d11', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02', 5000),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d12', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c04', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03', 4800),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d13', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01', 6000),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02', 6500),
  ('0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d15', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05', '0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b03', 6200)
ON CONFLICT (id) DO UPDATE SET price_cents = EXCLUDED.price_cents;
