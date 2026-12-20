-- Ejecutar en cuadrastock_demo. Las siete tablas se crean juntas.
BEGIN;
DO $$
BEGIN
    IF current_database() <> 'cuadrastock_demo' THEN
        RAISE EXCEPTION 'Abra Query Tool desde cuadrastock_demo y vuelva a ejecutar el script.';
    END IF;
END;
$$;

CREATE TABLE categorias (
    id BIGSERIAL PRIMARY KEY,

    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255),

    activo BOOLEAN NOT NULL DEFAULT TRUE,

    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP
);

CREATE TABLE marcas (
    id BIGSERIAL PRIMARY KEY,

    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255),

    activo BOOLEAN NOT NULL DEFAULT TRUE,

    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP
);

CREATE TABLE colores (
    id BIGSERIAL PRIMARY KEY,

    nombre VARCHAR(60) NOT NULL UNIQUE,
    color_hex VARCHAR(7),

    descripcion VARCHAR(255),

    activo BOOLEAN NOT NULL DEFAULT TRUE,

    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP,

    CONSTRAINT chk_color_hex
    CHECK (
        color_hex IS NULL
        OR color_hex ~ '^#[0-9A-Fa-f]{6}$'
    )
);

CREATE TABLE tallas (
    id BIGSERIAL PRIMARY KEY,

    nombre VARCHAR(20) NOT NULL UNIQUE,
    descripcion VARCHAR(255),

    activo BOOLEAN NOT NULL DEFAULT TRUE,

    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP
);

CREATE TABLE materiales (
    id BIGSERIAL PRIMARY KEY,

    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255),

    activo BOOLEAN NOT NULL DEFAULT TRUE,

    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP
);

CREATE TABLE productos (
    id BIGSERIAL PRIMARY KEY,

    codigo VARCHAR(30) NOT NULL UNIQUE,

    nombre VARCHAR(150) NOT NULL,

    descripcion TEXT,

    categoria_id BIGINT NOT NULL,

    marca_id BIGINT NOT NULL,

    imagen_url VARCHAR(500),

    activo BOOLEAN NOT NULL DEFAULT TRUE,

    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP,

    CONSTRAINT fk_productos_categoria
        FOREIGN KEY (categoria_id)
        REFERENCES categorias(id),

    CONSTRAINT fk_productos_marca
        FOREIGN KEY (marca_id)
        REFERENCES marcas(id)
);

CREATE TABLE variantes (
    id BIGSERIAL PRIMARY KEY,

    producto_id BIGINT NOT NULL,

    sku VARCHAR(50) NOT NULL UNIQUE,

    codigo_barras VARCHAR(50) UNIQUE,

    color_id BIGINT NOT NULL,

    talla_id BIGINT NOT NULL,

    material_id BIGINT,

    stock_actual INTEGER NOT NULL DEFAULT 0,

    stock_minimo INTEGER NOT NULL DEFAULT 0,

    activo BOOLEAN NOT NULL DEFAULT TRUE,

    fecha_creacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    fecha_actualizacion TIMESTAMP,

    CONSTRAINT fk_variantes_producto
        FOREIGN KEY (producto_id)
        REFERENCES productos(id),

    CONSTRAINT fk_variantes_color
        FOREIGN KEY (color_id)
        REFERENCES colores(id),

    CONSTRAINT fk_variantes_talla
        FOREIGN KEY (talla_id)
        REFERENCES tallas(id),

    CONSTRAINT fk_variantes_material
        FOREIGN KEY (material_id)
        REFERENCES materiales(id),

    CONSTRAINT chk_stock_actual
        CHECK (stock_actual >= 0),

    CONSTRAINT chk_stock_minimo
        CHECK (stock_minimo >= 0)
);

COMMIT;
