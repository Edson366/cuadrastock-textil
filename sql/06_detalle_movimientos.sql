-- Una fila por documento y SKU, para la página de detalle de Power BI.
BEGIN;
DO $$
BEGIN
    IF current_database() <> 'cuadrastock_demo' THEN
        RAISE EXCEPTION 'Abra Query Tool desde cuadrastock_demo.';
    END IF;
END;
$$;

CREATE OR REPLACE VIEW vw_detalle_movimientos AS
SELECT date_trunc('month', m.fecha)::date AS periodo,
       m.fecha, m.numero_documento, v.sku, t.nombre AS tipo,
       d.cantidad, d.cantidad * t.signo AS cambio_en_unidades
FROM movimientos_inventario AS m
JOIN detalles_movimiento AS d ON d.movimiento_id = m.id
JOIN variantes AS v ON v.id = d.variante_id
JOIN tipos_movimiento AS t ON t.id = m.tipo_movimiento_id;
COMMIT;

SELECT fecha, numero_documento, tipo, cambio_en_unidades
FROM vw_detalle_movimientos
WHERE periodo = DATE '2026-11-01' AND sku = 'POL-001-NEG-M'
ORDER BY fecha, numero_documento;
