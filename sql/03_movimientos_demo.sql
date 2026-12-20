-- Modelo de demostración: un documento puede contener varios SKU.
BEGIN;
DO $$
BEGIN
    IF current_database() <> 'cuadrastock_demo' THEN
        RAISE EXCEPTION 'Abra Query Tool desde cuadrastock_demo.';
    END IF;
END;
$$;

CREATE TABLE IF NOT EXISTS tipos_movimiento (
    id BIGSERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(50) NOT NULL,
    signo SMALLINT NOT NULL CHECK (signo IN (-1, 1))
);

CREATE TABLE IF NOT EXISTS movimientos_inventario (
    id BIGSERIAL PRIMARY KEY,
    numero_documento VARCHAR(30) NOT NULL UNIQUE,
    tipo_movimiento_id BIGINT NOT NULL REFERENCES tipos_movimiento(id),
    fecha TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS detalles_movimiento (
    id BIGSERIAL PRIMARY KEY,
    movimiento_id BIGINT NOT NULL REFERENCES movimientos_inventario(id),
    variante_id BIGINT NOT NULL REFERENCES variantes(id),
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    UNIQUE (movimiento_id, variante_id)
);

INSERT INTO tipos_movimiento (codigo, nombre, signo)
VALUES ('ING', 'Ingreso', 1), ('SAL', 'Salida', -1),
       ('AJU_POS', 'Ajuste positivo', 1), ('AJU_NEG', 'Ajuste negativo', -1)
ON CONFLICT (codigo) DO NOTHING;

INSERT INTO movimientos_inventario (numero_documento, tipo_movimiento_id, fecha)
VALUES ('VENTA-001', (SELECT id FROM tipos_movimiento WHERE codigo = 'SAL'), '2026-11-15')
ON CONFLICT (numero_documento) DO NOTHING;

INSERT INTO detalles_movimiento (movimiento_id, variante_id, cantidad)
VALUES (
    (SELECT id FROM movimientos_inventario WHERE numero_documento = 'VENTA-001'),
    (SELECT id FROM variantes WHERE sku = 'POL-001-NEG-M'),
    7
)
ON CONFLICT (movimiento_id, variante_id) DO NOTHING;
COMMIT;

SELECT m.numero_documento, v.sku, t.codigo AS tipo, d.cantidad,
       d.cantidad * t.signo AS cambio_en_unidades
FROM movimientos_inventario AS m
JOIN tipos_movimiento AS t ON t.id = m.tipo_movimiento_id
JOIN detalles_movimiento AS d ON d.movimiento_id = m.id
JOIN variantes AS v ON v.id = d.variante_id
WHERE m.numero_documento = 'VENTA-001';
