DELETE FROM orders WHERE customer_name LIKE 'Prueba automática%' OR id::text LIKE '00000000-0000-4000-8000-%';
