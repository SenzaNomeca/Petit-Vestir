# Base de datos

PostgreSQL (Neon). El esquema completo está en [`esquema.sql`](./esquema.sql) (v5). Tablas en singular, normalizadas.

## Tablas

| Grupo | Tablas |
|---|---|
| Usuarios del panel | `usuario` |
| Ubicación y envío | `departamento`, `ciudad`, `tarifa_envio` |
| Clientes | `cliente`, `direccion` |
| Catálogo | `categoria`, `color`, `talla`, `producto`, `producto_variante`, `producto_imagen`, `banner` |
| Pedidos | `pedido`, `pedido_item`, `pedido_asignacion`, `pedido_historial_estado`, `devolucion` |
| Comunicación | `notificacion` |

Vista: `v_ganancia_por_usuario`.

## Tipos

- `rol_usuario`: `admin`, `encargado`.
- `estado_pedido`: `disponible`, `en_proceso`, `enviado`, `completado`, `cancelado`, `devuelto`.

## Decisiones de diseño

- **Quién tiene el pedido:** no es una columna de `pedido` sino la tabla `pedido_asignacion`. La fila abierta (`liberado_en` nulo) es el responsable actual, incluso después de completarse. Cancelar la toma cierra la fila y el pedido vuelve a `disponible`; la última fila cerrada es el último que lo tomó. Un índice único parcial garantiza una sola asignación abierta por pedido.
- **Lo ganado:** la vista `v_ganancia_por_usuario` suma los totales de los pedidos `completado` de cada encargado y resta los reembolsos parciales de `devolucion`. Los pedidos `devuelto` no cuentan. Sin comisión.
- **Precio al comprar:** `pedido_item.precio_unitario` guarda el precio del momento, para que cambiar el precio de un producto no altere pedidos anteriores.
- **Totales:** `pedido.total` es `total_productos + costo_envio` (columna generada). La app calcula `total_productos` desde los ítems al crear el pedido, en la misma transacción.
- **Bajo pedido:** `producto_variante` (producto + color + talla) no lleva stock.
- **Envío:** `tarifa_envio` guarda precio y días estimados por ciudad, administrable desde el panel. Si Interrapidísimo ofrece API, esa tabla se reemplaza sin tocar el resto.
- **Cliente:** la cédula (CC) se guarda cifrada en `numero_documento_cifrado` (la app cifra y descifra; la clave va en variables de entorno). `numero_documento_hash` es un HMAC de la CC con una clave distinta y es único: sirve para buscar y evitar duplicados sin descifrar. `acepta_mensajes` y `acepta_mensajes_en` registran el consentimiento para fidelización.
- **Contacto del cliente:** `telefono` y `email` son obligatorios. El contacto habitual es WhatsApp; si `tiene_whatsapp` es falso, el panel muestra el teléfono para llamar.
- **Número y enlace del pedido:** `pedido.id` es el número visible y arranca en 1872. El cliente ve su pedido solo con `pedido.codigo_publico`, un código largo y aleatorio en el enlace de confirmación; no hay cuentas de cliente por ahora.
- **Guía de envío:** `pedido.numero_guia` guarda la guía de Interrapidísimo para que el cliente rastree su pedido.
- **Avisos al cliente:** son manuales por WhatsApp (botón que abre `wa.me` con el mensaje ya escrito). `notificacion` registra qué estado se avisó (`estado_pedido`), quién abrió el mensaje (`usuario_id`) y cuándo; no confirma la entrega del mensaje. El panel la usa para marcar "ya avisado". El aviso del cliente al negocio al hacer el pedido no se registra.
- **Mayoristas:** no se modelan; se tratan con un asesor por WhatsApp.
- **Categorías:** `categoria_padre_id` permite subcategorías (Niñas → tipos de vestido). Nulo = categoría principal.
- **Banner:** tabla `banner` (imagen, enlace, orden, activo), administrable desde el panel.
- **Más vendidos:** no es una columna; se calcula con una consulta sobre `pedido_item` de pedidos `completado` y se cachea.
- **Privacidad a los 2 años:** no se borran clientes (romperían pedidos y ganancias). Un cron diario anonimiza a quien lleva más de 2 años sin pedir (`ultimo_pedido_en`): reemplaza nombre, teléfono, correo y cédula por valores neutros, pone `numero_documento_hash = 'anon-' || id`, limpia sus direcciones y marca `anonimizado_en`.
- **Primer ingreso:** `usuario.debe_cambiar_password` es verdadero para cuentas con clave temporal; el panel obliga a cambiarla antes de continuar. Las contraseñas se guardan hasheadas (nunca en claro).
- **Enlace público:** `codigo_publico` es aleatorio de 128 bits (22 caracteres base64url). El `id` secuencial nunca se usa en rutas públicas.
