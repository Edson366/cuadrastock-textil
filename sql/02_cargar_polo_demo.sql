-- Datos ficticios para observar la relación entre producto y variante.
BEGIN;
DO $$
BEGIN
    IF current_database() <> 'cuadrastock_demo' THEN
        RAISE EXCEPTION 'Abra Query Tool desde cuadrastock_demo.';
    END IF;
END;
$$;

INSERT INTO categorias (codigo, nombre) VALUES ('POL', 'Polo')
ON CONFLICT (codigo) DO NOTHING;
INSERT INTO marcas (codigo, nombre) VALUES ('DEMO', 'Marca de muestra')
ON CONFLICT (codigo) DO NOTHING;
INSERT INTO colores (nombre, color_hex) VALUES ('Negro', '#000000')
ON CONFLICT (nombre) DO NOTHING;
INSERT INTO tallas (nombre) VALUES ('M'), ('L')
ON CONFLICT (nombre) DO NOTHING;

INSERT INTO productos (codigo, nombre, categoria_id, marca_id)
VALUES (
    'POL-001', 'Polo básico',
    (SELECT id FROM categorias WHERE codigo = 'POL'),
    (SELECT id FROM marcas WHERE codigo = 'DEMO')
)
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO variantes (producto_id, sku, color_id, talla_id)
SELECT p.id, p.codigo || '-NEG-' || t.nombre, c.id, t.id
FROM productos AS p
CROSS JOIN colores AS c
CROSS JOIN tallas AS t
WHERE p.codigo = 'POL-001' AND c.nombre = 'Negro' AND t.nombre IN ('M', 'L')
ON CONFLICT (sku) DO NOTHING;
COMMIT;

-- Ambas filas comparten un producto y tienen SKU distintos.
SELECT p.codigo AS producto, p.nombre, v.sku, c.nombre AS color, t.nombre AS talla
FROM variantes AS v
JOIN productos AS p ON p.id = v.producto_id
JOIN colores AS c ON c.id = v.color_id
JOIN tallas AS t ON t.id = v.talla_id
WHERE p.codigo = 'POL-001'
ORDER BY v.sku;
