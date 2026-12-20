-- Requiere los scripts 01 a 05 y los datos de noviembre.
DO $$
DECLARE
    venta_id BIGINT;
    sku_id BIGINT;
    filas_insertadas INTEGER;
    saldo BIGINT;
    unidades_salida BIGINT;
BEGIN
    IF current_database() <> 'cuadrastock_demo' THEN
        RAISE EXCEPTION 'Ejecute la prueba en cuadrastock_demo.';
    END IF;

    SELECT m.id, v.id INTO STRICT venta_id, sku_id
    FROM movimientos_inventario AS m
    JOIN detalles_movimiento AS d ON d.movimiento_id = m.id
    JOIN variantes AS v ON v.id = d.variante_id
    WHERE m.numero_documento = 'VENTA-001'
      AND v.sku = 'POL-001-NEG-M' AND d.cantidad = 7;

    INSERT INTO movimientos_inventario (numero_documento, tipo_movimiento_id, fecha)
    SELECT numero_documento, tipo_movimiento_id, fecha
    FROM movimientos_inventario WHERE id = venta_id
    ON CONFLICT (numero_documento) DO NOTHING;
    GET DIAGNOSTICS filas_insertadas = ROW_COUNT;
    IF filas_insertadas <> 0 THEN
        RAISE EXCEPTION 'Se duplicó el documento VENTA-001.';
    END IF;

    INSERT INTO detalles_movimiento (movimiento_id, variante_id, cantidad)
    VALUES (venta_id, sku_id, 7)
    ON CONFLICT (movimiento_id, variante_id) DO NOTHING;
    GET DIAGNOSTICS filas_insertadas = ROW_COUNT;
    IF filas_insertadas <> 0 THEN
        RAISE EXCEPTION 'Se duplicó el detalle de la talla M.';
    END IF;

    SELECT stock_esperado, salidas INTO STRICT saldo, unidades_salida
    FROM vw_conciliacion_mensual
    WHERE periodo = DATE '2026-11-01' AND sku = 'POL-001-NEG-M';
    IF saldo IS DISTINCT FROM 23 OR unidades_salida IS DISTINCT FROM 7 THEN
        RAISE EXCEPTION 'Resultado inesperado: saldo %, salidas %.', saldo, unidades_salida;
    END IF;
    RAISE NOTICE 'Prueba aprobada. VENTA-001: 7 unidades de salida y 23 de stock esperado.';
END;
$$;
