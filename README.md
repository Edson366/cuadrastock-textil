# CuadraStock Textil

Proyecto de portafolio de Edson Morales Velasquez. Conciliación mensual de inventario textil con PostgreSQL, Power BI y Excel.

![Resumen de cierre en Power BI con dos SKU y un filtro por estado. La talla M presenta un faltante de dos unidades y la talla L está pendiente de conteo.](powerbi/resumen-cierre.png)

En noviembre hay 31 polos esperados entre ambas tallas. El conteo físico cubre solo la talla M, con 21 unidades contadas de 23 esperadas. La diferencia de −2 corresponde a esa talla. El faltante total del almacén sigue pendiente hasta contar la talla L.

## Problema

Al cerrar el mes, el encargado de un almacén textil necesita identificar qué variantes de prenda presentan diferencias entre el inventario registrado y las unidades contadas. Cada variante identifica una combinación de modelo, talla y color.

## Alcance de la primera versión

La demo representa un almacén en noviembre de 2026. Los scripts de [sql](sql/) cargan datos ficticios de apertura, movimientos y conteo físico en PostgreSQL. El [informe de Power BI](powerbi/CuadraStock.pbix) presenta dos páginas: **Resumen de cierre** muestra las diferencias por SKU y **Detalle de movimientos** muestra los documentos que explican el saldo esperado. El [libro de Excel](pruebas/validacion_noviembre.xlsx) permite contrastar el cálculo de forma independiente.

Para seguir un caso, busca `POL-001-NEG-M` en ambas páginas. El stock inicial de 20 polos, el ingreso de 10 (`INGRESO-001`) y la salida de 7 (`VENTA-001`) dejan 23 unidades esperadas. Se contaron 21, por lo que el cierre registra un faltante de 2.

## Explorar el informe

1. Abre el archivo PBIX en Power BI Desktop y entra a **Resumen de cierre**.
2. En el filtro **estado**, selecciona **Faltante**. El SKU `POL-001-NEG-M` presenta una diferencia de −2. Limpia el filtro para ver también la talla L pendiente de conteo.
3. Abre **Detalle de movimientos** y localiza ese mismo SKU para consultar el ingreso y la venta.

## Reproducir la demo

Con PostgreSQL y pgAdmin, ejecuta `sql/00_crear_base_demo.sql` desde la base `postgres` si todavía necesitas crear `cuadrastock_demo`. En una base de demostración vacía, abre Query Tool desde `cuadrastock_demo` y ejecuta los scripts 01 a 06 de la carpeta `sql` en orden. Luego ejecuta `pruebas/01_venta_duplicada.sql` y revisa el aviso de aprobación en **Messages**. Para actualizar el informe desde tu instalación, conecta Power BI a esa base con tus credenciales locales.

## Regla acordada

Un conteo de cero indica que la variante fue revisada y se encontraron cero unidades. Cuando falte el registro de conteo, el estado será «Sin registro de conteo» y la diferencia quedará pendiente.

## Hitos

Pruebas verificadas en la demo de noviembre de 2026:

- En Excel, la talla L con conteo vacío queda pendiente. Con un conteo de cero presenta un faltante de ocho unidades.
- En PostgreSQL, al reintentar la carga de `VENTA-001`, la talla M mantiene siete unidades de salida y un saldo esperado de 23. Se puede repetir la prueba con `pruebas/01_venta_duplicada.sql`.

- [x] Definir las reglas y resolver manualmente el primer caso de prueba.
- [ ] Implementar la conciliación en SQL y verificar coincidencias, faltantes, sobrantes, movimientos duplicados y conteos ausentes.
- [ ] Construir el tablero y documentar una diferencia desde la captura hasta los movimientos de origen.
- [ ] Reproducir los resultados desde una copia limpia y publicar la versión `v1.0` con la demostración y una descripción para CV y LinkedIn.
