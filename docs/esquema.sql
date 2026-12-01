-- Petit Vestir · Esquema PostgreSQL (Neon) · v5
-- Tablas en singular. Dinero en COP. Fechas en timestamptz.

-- ============ TIPOS ============
CREATE TYPE rol_usuario         AS ENUM ('admin', 'encargado');
CREATE TYPE estado_pedido       AS ENUM ('disponible', 'en_proceso', 'enviado', 'completado', 'cancelado', 'devuelto');

-- ============ USUARIOS DEL PANEL ============
CREATE TABLE usuario (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre        TEXT        NOT NULL,
    email         TEXT        NOT NULL UNIQUE,
    password_hash TEXT        NOT NULL,
    rol           rol_usuario NOT NULL DEFAULT 'encargado',
    debe_cambiar_password BOOLEAN NOT NULL DEFAULT TRUE,   -- el usuario cambia la clave temporal en su primer ingreso
    activo        BOOLEAN     NOT NULL DEFAULT TRUE,
    creado_en     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============ UBICACIÓN Y ENVÍO ============
CREATE TABLE departamento (
    id     SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE
);

CREATE TABLE ciudad (
    id              INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    departamento_id SMALLINT NOT NULL REFERENCES departamento(id),
    nombre          TEXT     NOT NULL,
    UNIQUE (departamento_id, nombre)
);

-- Tarifa y tiempo estimado por ciudad (administrable desde el panel).
-- Si luego Interrapidísimo ofrece API, este dato se reemplaza sin tocar el resto.
CREATE TABLE tarifa_envio (
    id             INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ciudad_id      INT           NOT NULL UNIQUE REFERENCES ciudad(id),
    transportadora TEXT          NOT NULL DEFAULT 'Interrapidisimo',
    precio         NUMERIC(12,2) NOT NULL CHECK (precio >= 0),
    dias_min       SMALLINT      NOT NULL CHECK (dias_min >= 0),
    dias_max       SMALLINT      NOT NULL CHECK (dias_max >= dias_min),
    activo         BOOLEAN       NOT NULL DEFAULT TRUE
);

-- ============ CLIENTES ============
CREATE TABLE cliente (
    id                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre             TEXT        NOT NULL,
    numero_documento_cifrado TEXT     NOT NULL,          -- CC cifrada en la app (AES-256-GCM); la clave vive en variables de entorno
    numero_documento_hash    TEXT     NOT NULL UNIQUE,   -- HMAC-SHA256 de la CC (con otra clave), para buscar y evitar duplicados
    telefono           TEXT        NOT NULL,
    tiene_whatsapp     BOOLEAN     NOT NULL DEFAULT TRUE,
    email              TEXT        NOT NULL,   -- obligatorio: contacto y posible consulta del pedido
    acepta_mensajes    BOOLEAN     NOT NULL DEFAULT FALSE,  -- fidelización / promociones
    acepta_mensajes_en TIMESTAMPTZ,                          -- cuándo dio el consentimiento
    ultimo_pedido_en   TIMESTAMPTZ NOT NULL DEFAULT now(),   -- base de los 2 años para anonimizar
    anonimizado_en     TIMESTAMPTZ,                          -- cuándo se anonimizaron sus datos (no se borran filas)
    creado_en          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_cliente_anonimizable ON cliente(ultimo_pedido_en) WHERE anonimizado_en IS NULL;

CREATE TABLE direccion (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cliente_id   BIGINT NOT NULL REFERENCES cliente(id) ON DELETE CASCADE,
    ciudad_id    INT    NOT NULL REFERENCES ciudad(id),
    direccion    TEXT   NOT NULL,
    barrio       TEXT,
    indicaciones TEXT,
    creado_en    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_direccion_cliente ON direccion(cliente_id);

-- ============ CATÁLOGO ============
CREATE TABLE categoria (
    id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT    NOT NULL UNIQUE,
    slug   TEXT    NOT NULL UNIQUE,
    activa BOOLEAN NOT NULL DEFAULT TRUE,
    categoria_padre_id INT REFERENCES categoria(id)   -- NULL = categoría principal (Niñas); con valor = subcategoría
);

CREATE TABLE color (
    id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE,
    hex    CHAR(7) CHECK (hex ~ '^#[0-9A-Fa-f]{6}$')
);

CREATE TABLE talla (
    id     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre TEXT     NOT NULL UNIQUE,   -- '2', '4', '6', '12m', etc.
    orden  SMALLINT NOT NULL DEFAULT 0
);

CREATE TABLE producto (
    id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    categoria_id INT           NOT NULL REFERENCES categoria(id),
    nombre       TEXT          NOT NULL,
    slug         TEXT          NOT NULL UNIQUE,
    descripcion  TEXT,
    precio       NUMERIC(12,2) NOT NULL CHECK (precio >= 0),
    activo       BOOLEAN       NOT NULL DEFAULT TRUE,
    creado_en    TIMESTAMPTZ   NOT NULL DEFAULT now()
);
CREATE INDEX idx_producto_categoria ON producto(categoria_id);

-- Bajo pedido: las variantes no llevan stock.
CREATE TABLE producto_variante (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id BIGINT  NOT NULL REFERENCES producto(id) ON DELETE CASCADE,
    color_id    INT     NOT NULL REFERENCES color(id),
    talla_id    INT     NOT NULL REFERENCES talla(id),
    activa      BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (producto_id, color_id, talla_id)
);

CREATE TABLE producto_imagen (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    producto_id BIGINT   NOT NULL REFERENCES producto(id) ON DELETE CASCADE,
    color_id    INT      REFERENCES color(id),   -- NULL = imagen general del producto
    url         TEXT     NOT NULL,
    orden       SMALLINT NOT NULL DEFAULT 0
);
CREATE INDEX idx_producto_imagen_producto ON producto_imagen(producto_id);

-- Banner del inicio (administrable desde el panel).
CREATE TABLE banner (
    id         INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    imagen_url TEXT     NOT NULL,
    enlace     TEXT,
    orden      SMALLINT NOT NULL DEFAULT 0,
    activo     BOOLEAN  NOT NULL DEFAULT TRUE
);

-- ============ PEDIDOS ============
CREATE TABLE pedido (
    id                 BIGINT GENERATED ALWAYS AS IDENTITY (START WITH 1872) PRIMARY KEY,   -- número visible del pedido
    codigo_publico     TEXT          NOT NULL UNIQUE,   -- código largo aleatorio del enlace de confirmación (se guarda tal cual: los avisos reenvían el enlace)
    cliente_id         BIGINT        NOT NULL REFERENCES cliente(id),
    direccion_id       BIGINT        NOT NULL REFERENCES direccion(id),
    estado             estado_pedido NOT NULL DEFAULT 'disponible',
    comentario_cliente TEXT,
    numero_guia        TEXT,                            -- guía de Interrapidísimo; la escribe el encargado al marcar 'enviado'
    -- La app calcula total_productos desde pedido_item al crear el pedido (misma transacción).
    total_productos    NUMERIC(12,2) NOT NULL CHECK (total_productos >= 0),
    costo_envio        NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (costo_envio >= 0),
    total              NUMERIC(12,2) GENERATED ALWAYS AS (total_productos + costo_envio) STORED,
    creado_en          TIMESTAMPTZ   NOT NULL DEFAULT now(),   -- fecha y hora exacta del pedido
    completado_en      TIMESTAMPTZ
);
CREATE INDEX idx_pedido_estado  ON pedido(estado);
CREATE INDEX idx_pedido_creado  ON pedido(creado_en DESC);
CREATE INDEX idx_pedido_cliente ON pedido(cliente_id);

CREATE TABLE pedido_item (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id       BIGINT        NOT NULL REFERENCES pedido(id) ON DELETE CASCADE,
    variante_id     BIGINT        NOT NULL REFERENCES producto_variante(id),
    cantidad        INT           NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(12,2) NOT NULL CHECK (precio_unitario >= 0),  -- precio al momento de la compra
    subtotal        NUMERIC(12,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED
);
CREATE INDEX idx_pedido_item_pedido ON pedido_item(pedido_id);

-- Quién tiene el pedido. Asignación abierta (liberado_en NULL) = responsable actual,
-- incluso después de completarse. Cancelar la toma cierra la fila y el pedido vuelve a 'disponible';
-- la última fila cerrada es "el último que lo tomó".
CREATE TABLE pedido_asignacion (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id   BIGINT      NOT NULL REFERENCES pedido(id) ON DELETE CASCADE,
    usuario_id  BIGINT      NOT NULL REFERENCES usuario(id),
    tomado_en   TIMESTAMPTZ NOT NULL DEFAULT now(),
    liberado_en TIMESTAMPTZ,
    CHECK (liberado_en IS NULL OR liberado_en >= tomado_en)
);
CREATE UNIQUE INDEX uq_pedido_asignacion_abierta ON pedido_asignacion(pedido_id) WHERE liberado_en IS NULL;
CREATE INDEX idx_pedido_asignacion_usuario ON pedido_asignacion(usuario_id);

CREATE TABLE pedido_historial_estado (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id  BIGINT        NOT NULL REFERENCES pedido(id) ON DELETE CASCADE,
    estado     estado_pedido NOT NULL,
    usuario_id BIGINT        REFERENCES usuario(id),   -- NULL = sistema o cliente
    creado_en  TIMESTAMPTZ   NOT NULL DEFAULT now()
);
CREATE INDEX idx_pedido_historial_pedido ON pedido_historial_estado(pedido_id);

-- Reembolsos parciales (el pedido sigue 'completado'). Una devolución total
-- pasa el pedido a 'devuelto' y deja de contar en lo ganado.
CREATE TABLE devolucion (
    id             BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id      BIGINT        NOT NULL REFERENCES pedido(id),
    monto          NUMERIC(12,2) NOT NULL CHECK (monto > 0),
    motivo         TEXT,
    registrado_por BIGINT        NOT NULL REFERENCES usuario(id),
    creado_en      TIMESTAMPTZ   NOT NULL DEFAULT now()
);
CREATE INDEX idx_devolucion_pedido ON devolucion(pedido_id);

-- Avisos manuales por WhatsApp: registra que un usuario abrió el mensaje listo para enviar al cliente.
CREATE TABLE notificacion (
    id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pedido_id     BIGINT        NOT NULL REFERENCES pedido(id) ON DELETE CASCADE,
    estado_pedido estado_pedido NOT NULL,                   -- estado que se avisó
    usuario_id    BIGINT        NOT NULL REFERENCES usuario(id),
    creado_en     TIMESTAMPTZ   NOT NULL DEFAULT now()
);
CREATE INDEX idx_notificacion_pedido ON notificacion(pedido_id);

-- ============ VISTA: LO GANADO POR ENCARGADO ============
-- Encargado: filtra por su usuario_id. Admin: ve todas las filas para repartir pagos.
-- Neto = suma de totales de pedidos 'completado' menos reembolsos parciales de esos pedidos.
-- Los pedidos 'devuelto' no cuentan.
CREATE VIEW v_ganancia_por_usuario AS
SELECT
    u.id                                                        AS usuario_id,
    u.nombre,
    COUNT(p.id)                                                 AS pedidos_completados,
    COALESCE(SUM(p.total), 0)                                   AS total_vendido,
    COALESCE(SUM(d.reembolsado), 0)                             AS total_reembolsado,
    COALESCE(SUM(p.total), 0) - COALESCE(SUM(d.reembolsado), 0) AS total_neto
FROM usuario u
LEFT JOIN pedido_asignacion a ON a.usuario_id = u.id AND a.liberado_en IS NULL
LEFT JOIN pedido p            ON p.id = a.pedido_id AND p.estado = 'completado'
LEFT JOIN (
    SELECT pedido_id, SUM(monto) AS reembolsado
    FROM devolucion
    GROUP BY pedido_id
) d ON d.pedido_id = p.id
WHERE u.rol = 'encargado'
GROUP BY u.id, u.nombre;
