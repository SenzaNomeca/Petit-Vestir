-- CreateEnum
CREATE TYPE "rol_usuario" AS ENUM ('admin', 'encargado');

-- CreateEnum
CREATE TYPE "estado_pedido" AS ENUM ('disponible', 'en_proceso', 'enviado', 'completado', 'cancelado', 'devuelto');

-- CreateTable
CREATE TABLE "usuario" (
    "id" BIGSERIAL NOT NULL,
    "nombre" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "rol" "rol_usuario" NOT NULL DEFAULT 'encargado',
    "debe_cambiar_password" BOOLEAN NOT NULL DEFAULT true,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "usuario_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "departamento" (
    "id" SMALLSERIAL NOT NULL,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "departamento_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ciudad" (
    "id" SERIAL NOT NULL,
    "departamento_id" SMALLINT NOT NULL,
    "nombre" TEXT NOT NULL,

    CONSTRAINT "ciudad_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "tarifa_envio" (
    "id" SERIAL NOT NULL,
    "ciudad_id" INTEGER NOT NULL,
    "transportadora" TEXT NOT NULL DEFAULT 'Interrapidisimo',
    "precio" DECIMAL(12,2) NOT NULL,
    "dias_min" SMALLINT NOT NULL,
    "dias_max" SMALLINT NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "tarifa_envio_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cliente" (
    "id" BIGSERIAL NOT NULL,
    "nombre" TEXT NOT NULL,
    "numero_documento_cifrado" TEXT NOT NULL,
    "numero_documento_hash" TEXT NOT NULL,
    "telefono" TEXT NOT NULL,
    "tiene_whatsapp" BOOLEAN NOT NULL DEFAULT true,
    "email" TEXT NOT NULL,
    "acepta_mensajes" BOOLEAN NOT NULL DEFAULT false,
    "acepta_mensajes_en" TIMESTAMPTZ(6),
    "ultimo_pedido_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "anonimizado_en" TIMESTAMPTZ(6),
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cliente_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "direccion" (
    "id" BIGSERIAL NOT NULL,
    "cliente_id" BIGINT NOT NULL,
    "ciudad_id" INTEGER NOT NULL,
    "direccion" TEXT NOT NULL,
    "barrio" TEXT,
    "indicaciones" TEXT,
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "direccion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categoria" (
    "id" SERIAL NOT NULL,
    "categoria_padre_id" INTEGER,
    "nombre" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "activa" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "categoria_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "color" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,
    "hex" CHAR(7),

    CONSTRAINT "color_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "talla" (
    "id" SERIAL NOT NULL,
    "nombre" TEXT NOT NULL,
    "orden" SMALLINT NOT NULL DEFAULT 0,

    CONSTRAINT "talla_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "producto" (
    "id" BIGSERIAL NOT NULL,
    "categoria_id" INTEGER NOT NULL,
    "nombre" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "descripcion" TEXT,
    "precio" DECIMAL(12,2) NOT NULL,
    "activo" BOOLEAN NOT NULL DEFAULT true,
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "producto_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "producto_variante" (
    "id" BIGSERIAL NOT NULL,
    "producto_id" BIGINT NOT NULL,
    "color_id" INTEGER NOT NULL,
    "talla_id" INTEGER NOT NULL,
    "activa" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "producto_variante_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "producto_imagen" (
    "id" BIGSERIAL NOT NULL,
    "producto_id" BIGINT NOT NULL,
    "color_id" INTEGER,
    "url" TEXT NOT NULL,
    "orden" SMALLINT NOT NULL DEFAULT 0,

    CONSTRAINT "producto_imagen_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "banner" (
    "id" SERIAL NOT NULL,
    "imagen_url" TEXT NOT NULL,
    "enlace" TEXT,
    "orden" SMALLINT NOT NULL DEFAULT 0,
    "activo" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "banner_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pedido" (
    "id" BIGSERIAL NOT NULL,
    "codigo_publico" TEXT NOT NULL,
    "cliente_id" BIGINT NOT NULL,
    "direccion_id" BIGINT NOT NULL,
    "estado" "estado_pedido" NOT NULL DEFAULT 'disponible',
    "comentario_cliente" TEXT,
    "numero_guia" TEXT,
    "total_productos" DECIMAL(12,2) NOT NULL,
    "costo_envio" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "total" DECIMAL(12,2) GENERATED ALWAYS AS ("total_productos" + "costo_envio") STORED,
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completado_en" TIMESTAMPTZ(6),

    CONSTRAINT "pedido_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pedido_item" (
    "id" BIGSERIAL NOT NULL,
    "pedido_id" BIGINT NOT NULL,
    "variante_id" BIGINT NOT NULL,
    "cantidad" INTEGER NOT NULL,
    "precio_unitario" DECIMAL(12,2) NOT NULL,
    "subtotal" DECIMAL(12,2) GENERATED ALWAYS AS ("cantidad" * "precio_unitario") STORED,

    CONSTRAINT "pedido_item_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pedido_asignacion" (
    "id" BIGSERIAL NOT NULL,
    "pedido_id" BIGINT NOT NULL,
    "usuario_id" BIGINT NOT NULL,
    "tomado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "liberado_en" TIMESTAMPTZ(6),

    CONSTRAINT "pedido_asignacion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "pedido_historial_estado" (
    "id" BIGSERIAL NOT NULL,
    "pedido_id" BIGINT NOT NULL,
    "estado" "estado_pedido" NOT NULL,
    "usuario_id" BIGINT,
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pedido_historial_estado_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "devolucion" (
    "id" BIGSERIAL NOT NULL,
    "pedido_id" BIGINT NOT NULL,
    "monto" DECIMAL(12,2) NOT NULL,
    "motivo" TEXT,
    "registrado_por" BIGINT NOT NULL,
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "devolucion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notificacion" (
    "id" BIGSERIAL NOT NULL,
    "pedido_id" BIGINT NOT NULL,
    "estado_pedido" "estado_pedido" NOT NULL,
    "usuario_id" BIGINT NOT NULL,
    "creado_en" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notificacion_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "usuario_email_key" ON "usuario"("email");

-- CreateIndex
CREATE UNIQUE INDEX "departamento_nombre_key" ON "departamento"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "ciudad_departamento_id_nombre_key" ON "ciudad"("departamento_id", "nombre");

-- CreateIndex
CREATE UNIQUE INDEX "tarifa_envio_ciudad_id_key" ON "tarifa_envio"("ciudad_id");

-- CreateIndex
CREATE UNIQUE INDEX "cliente_numero_documento_hash_key" ON "cliente"("numero_documento_hash");

-- CreateIndex
CREATE INDEX "direccion_cliente_id_idx" ON "direccion"("cliente_id");

-- CreateIndex
CREATE UNIQUE INDEX "categoria_nombre_key" ON "categoria"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "categoria_slug_key" ON "categoria"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "color_nombre_key" ON "color"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "talla_nombre_key" ON "talla"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "producto_slug_key" ON "producto"("slug");

-- CreateIndex
CREATE INDEX "producto_categoria_id_idx" ON "producto"("categoria_id");

-- CreateIndex
CREATE UNIQUE INDEX "producto_variante_producto_id_color_id_talla_id_key" ON "producto_variante"("producto_id", "color_id", "talla_id");

-- CreateIndex
CREATE INDEX "producto_imagen_producto_id_idx" ON "producto_imagen"("producto_id");

-- CreateIndex
CREATE UNIQUE INDEX "pedido_codigo_publico_key" ON "pedido"("codigo_publico");

-- CreateIndex
CREATE INDEX "pedido_estado_idx" ON "pedido"("estado");

-- CreateIndex
CREATE INDEX "pedido_creado_en_idx" ON "pedido"("creado_en" DESC);

-- CreateIndex
CREATE INDEX "pedido_cliente_id_idx" ON "pedido"("cliente_id");

-- CreateIndex
CREATE INDEX "pedido_item_pedido_id_idx" ON "pedido_item"("pedido_id");

-- CreateIndex
CREATE INDEX "pedido_asignacion_usuario_id_idx" ON "pedido_asignacion"("usuario_id");

-- CreateIndex
CREATE INDEX "pedido_historial_estado_pedido_id_idx" ON "pedido_historial_estado"("pedido_id");

-- CreateIndex
CREATE INDEX "devolucion_pedido_id_idx" ON "devolucion"("pedido_id");

-- CreateIndex
CREATE INDEX "notificacion_pedido_id_idx" ON "notificacion"("pedido_id");

-- AddForeignKey
ALTER TABLE "ciudad" ADD CONSTRAINT "ciudad_departamento_id_fkey" FOREIGN KEY ("departamento_id") REFERENCES "departamento"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "tarifa_envio" ADD CONSTRAINT "tarifa_envio_ciudad_id_fkey" FOREIGN KEY ("ciudad_id") REFERENCES "ciudad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "direccion" ADD CONSTRAINT "direccion_cliente_id_fkey" FOREIGN KEY ("cliente_id") REFERENCES "cliente"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "direccion" ADD CONSTRAINT "direccion_ciudad_id_fkey" FOREIGN KEY ("ciudad_id") REFERENCES "ciudad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "categoria" ADD CONSTRAINT "categoria_categoria_padre_id_fkey" FOREIGN KEY ("categoria_padre_id") REFERENCES "categoria"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "producto" ADD CONSTRAINT "producto_categoria_id_fkey" FOREIGN KEY ("categoria_id") REFERENCES "categoria"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "producto_variante" ADD CONSTRAINT "producto_variante_producto_id_fkey" FOREIGN KEY ("producto_id") REFERENCES "producto"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "producto_variante" ADD CONSTRAINT "producto_variante_color_id_fkey" FOREIGN KEY ("color_id") REFERENCES "color"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "producto_variante" ADD CONSTRAINT "producto_variante_talla_id_fkey" FOREIGN KEY ("talla_id") REFERENCES "talla"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "producto_imagen" ADD CONSTRAINT "producto_imagen_producto_id_fkey" FOREIGN KEY ("producto_id") REFERENCES "producto"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "producto_imagen" ADD CONSTRAINT "producto_imagen_color_id_fkey" FOREIGN KEY ("color_id") REFERENCES "color"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido" ADD CONSTRAINT "pedido_cliente_id_fkey" FOREIGN KEY ("cliente_id") REFERENCES "cliente"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido" ADD CONSTRAINT "pedido_direccion_id_fkey" FOREIGN KEY ("direccion_id") REFERENCES "direccion"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido_item" ADD CONSTRAINT "pedido_item_pedido_id_fkey" FOREIGN KEY ("pedido_id") REFERENCES "pedido"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido_item" ADD CONSTRAINT "pedido_item_variante_id_fkey" FOREIGN KEY ("variante_id") REFERENCES "producto_variante"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido_asignacion" ADD CONSTRAINT "pedido_asignacion_pedido_id_fkey" FOREIGN KEY ("pedido_id") REFERENCES "pedido"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido_asignacion" ADD CONSTRAINT "pedido_asignacion_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido_historial_estado" ADD CONSTRAINT "pedido_historial_estado_pedido_id_fkey" FOREIGN KEY ("pedido_id") REFERENCES "pedido"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "pedido_historial_estado" ADD CONSTRAINT "pedido_historial_estado_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuario"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devolucion" ADD CONSTRAINT "devolucion_pedido_id_fkey" FOREIGN KEY ("pedido_id") REFERENCES "pedido"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "devolucion" ADD CONSTRAINT "devolucion_registrado_por_fkey" FOREIGN KEY ("registrado_por") REFERENCES "usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notificacion" ADD CONSTRAINT "notificacion_pedido_id_fkey" FOREIGN KEY ("pedido_id") REFERENCES "pedido"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notificacion" ADD CONSTRAINT "notificacion_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


-- ===== Ajustes manuales (lo que Prisma no cubre) =====
ALTER SEQUENCE "pedido_id_seq" RESTART WITH 1872;

CREATE UNIQUE INDEX "uq_pedido_asignacion_abierta" ON "pedido_asignacion"("pedido_id") WHERE "liberado_en" IS NULL;
CREATE INDEX "idx_cliente_anonimizable" ON "cliente"("ultimo_pedido_en") WHERE "anonimizado_en" IS NULL;

ALTER TABLE "tarifa_envio" ADD CONSTRAINT "tarifa_precio_chk" CHECK ("precio" >= 0);
ALTER TABLE "tarifa_envio" ADD CONSTRAINT "tarifa_dias_min_chk" CHECK ("dias_min" >= 0);
ALTER TABLE "tarifa_envio" ADD CONSTRAINT "tarifa_dias_chk" CHECK ("dias_max" >= "dias_min");
ALTER TABLE "color" ADD CONSTRAINT "color_hex_chk" CHECK ("hex" ~ '^#[0-9A-Fa-f]{6}$');
ALTER TABLE "producto" ADD CONSTRAINT "producto_precio_chk" CHECK ("precio" >= 0);
ALTER TABLE "pedido" ADD CONSTRAINT "pedido_total_productos_chk" CHECK ("total_productos" >= 0);
ALTER TABLE "pedido" ADD CONSTRAINT "pedido_costo_envio_chk" CHECK ("costo_envio" >= 0);
ALTER TABLE "pedido_item" ADD CONSTRAINT "item_cantidad_chk" CHECK ("cantidad" > 0);
ALTER TABLE "pedido_item" ADD CONSTRAINT "item_precio_chk" CHECK ("precio_unitario" >= 0);
ALTER TABLE "pedido_asignacion" ADD CONSTRAINT "asignacion_fechas_chk" CHECK ("liberado_en" IS NULL OR "liberado_en" >= "tomado_en");
ALTER TABLE "devolucion" ADD CONSTRAINT "devolucion_monto_chk" CHECK ("monto" > 0);

CREATE VIEW "v_ganancia_por_usuario" AS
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