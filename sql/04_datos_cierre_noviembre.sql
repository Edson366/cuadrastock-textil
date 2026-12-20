-- Apertura y conteo de cierre del mes para un solo almacén.
BEGIN;
DO $$
BEGIN
    IF current_database() <> 'cuadrastock_demo' THEN
        RAISE EXCEPTION 'Abra Query Tool desde cuadrastock_demo.';
    END IF;
END;
$$;

CREATE TABLE IF NOT EXISTS saldos_apertura (
    periodo DATE NOT NULL CHECK (EXTRACT(DAY FROM periodo) = 1),
    variante_id BIGINT NOT NULL REFERENCES variantes(id),
    cantidad INTEGER NOT NULL CHECK (cantidad >= 0),
    PRIMARY KEY (periodo, variante_id)
);

CREATE TABLE IF NOT EXISTS conteos_cierre (
    periodo DATE NOT NULL CHECK (EXTRACT(DAY FROM periodo) = 1),
    variante_id BIGINT NOT NULL REFERENCES variantes(id),
    cantidad INTEGER NOT NULL CHECK (cantidad >= 0),
    PRIMARY KEY (periodo, variante_id)
);

-- El primer día identifica el mes tanto para la apertura como para el cierre.
INSERT INTO saldos_apertura (periodo, variante_id, cantidad)
VALUES
    ('2026-11-01', (SELECT id FROM variantes WHERE sku = 'POL-001-NEG-M'), 20),
    ('2026-11-01', (SELECT id FROM variantes WHERE sku = 'POL-001-NEG-L'), 8)
ON CONFLICT (periodo, variante_id) DO NOTHING;

INSERT INTO movimientos_inventario (numero_documento, tipo_movimiento_id, fecha)
VALUES ('INGRESO-001', (SELECT id FROM tipos_movimiento WHERE codigo = 'ING'), '2026-11-05')
ON CONFLICT (numero_documento) DO NOTHING;

INSERT INTO detalles_movimiento (movimiento_id, variante_id, cantidad)
VALUES (
    (SELECT id FROM movimientos_inventario WHERE numero_documento = 'INGRESO-001'),
    (SELECT id FROM variantes WHERE sku = 'POL-001-NEG-M'),
    10
)
ON CONFLICT (movimiento_id, variante_id) DO NOTHING;

-- La talla L queda pendiente de conteo.
INSERT INTO conteos_cierre (periodo, variante_id, cantidad)
VALUES ('2026-11-01', (SELECT id FROM variantes WHERE sku = 'POL-001-NEG-M'), 21)
ON CONFLICT (periodo, variante_id) DO NOTHING;
COMMIT;

SELECT v.sku, a.cantidad AS apertura, c.cantidad AS conteo_fisico
FROM saldos_apertura AS a
JOIN variantes AS v ON v.id = a.variante_id
LEFT JOIN conteos_cierre AS c
    ON c.variante_id = a.variante_id AND c.periodo = a.periodo
WHERE a.periodo = DATE '2026-11-01'
ORDER BY v.sku;
