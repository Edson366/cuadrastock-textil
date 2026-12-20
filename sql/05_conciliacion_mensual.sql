-- Ejecutar en cuadrastock_demo. Cada fila representa un SKU con stock inicial en el mes.
BEGIN;
DO $$
BEGIN
    IF current_database() <> 'cuadrastock_demo' THEN
        RAISE EXCEPTION 'Abra Query Tool desde cuadrastock_demo.';
    END IF;
END;
$$;

CREATE OR REPLACE VIEW vw_conciliacion_mensual AS
WITH movimientos_mes AS (
    SELECT DATE(date_trunc('month', m.fecha)) AS periodo,
           d.variante_id,
           SUM(CASE WHEN t.signo = 1 THEN d.cantidad ELSE 0 END) AS entradas,
           SUM(CASE WHEN t.signo = -1 THEN d.cantidad ELSE 0 END) AS salidas
    FROM movimientos_inventario AS m
    JOIN detalles_movimiento AS d ON d.movimiento_id = m.id
    JOIN tipos_movimiento AS t ON t.id = m.tipo_movimiento_id
    GROUP BY DATE(date_trunc('month', m.fecha)), d.variante_id
), saldos AS (
    SELECT a.periodo, v.sku, a.cantidad AS stock_inicial,
           COALESCE(m.entradas, 0) AS entradas,
           COALESCE(m.salidas, 0) AS salidas,
           c.cantidad AS conteo_fisico
    FROM saldos_apertura AS a
    JOIN variantes AS v ON v.id = a.variante_id
    LEFT JOIN movimientos_mes AS m ON m.periodo = a.periodo AND m.variante_id = a.variante_id
    LEFT JOIN conteos_cierre AS c ON c.periodo = a.periodo AND c.variante_id = a.variante_id
), esperado AS (
    SELECT saldos.*, stock_inicial + entradas - salidas AS stock_esperado
    FROM saldos
)
SELECT periodo, sku, stock_inicial, entradas, salidas, stock_esperado, conteo_fisico,
       conteo_fisico - stock_esperado AS diferencia,
       CASE
           WHEN conteo_fisico IS NULL THEN 'Sin registro de conteo'
           WHEN conteo_fisico < stock_esperado THEN 'Faltante'
           WHEN conteo_fisico > stock_esperado THEN 'Sobrante'
           ELSE 'Cuadra'
       END AS estado
FROM esperado;
COMMIT;

SELECT * FROM vw_conciliacion_mensual
WHERE periodo = DATE '2026-11-01'
ORDER BY sku;
