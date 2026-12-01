# Funcionalidades del MVP

## Todo el sitio

- Botón flotante de WhatsApp visible en todas las páginas, con tres finalidades:
  1. Comprar hablando con un asesor.
  2. Pedidos mayoristas (descuento al superar la docena).
  3. Preguntas, por ejemplo dudas de talla.
- Información de contacto en el header o en el banner.

## Cliente (sitio público)

- Ver el catálogo por categorías, con vestidos, colores y tallas.
- Ver los más vendidos en el inicio (automático, según pedidos completados).
- Armar el pedido: vestido(s), color(es), talla y cantidad.
- Antes de hacer el pedido:
  - Ingresar nombre, teléfono, correo y número de documento (CC).
  - Señalar la dirección de envío.
  - Dejar un comentario (dirección, talla u otra novedad).
  - Ver el costo y el tiempo estimado de envío.
- Pago contra entrega.
- Enviar su pedido ya escrito al WhatsApp del negocio con un botón, y recibir por WhatsApp el aviso de cada cambio de estado.

## Encargado (panel de pedidos)

- Ver los pedidos disponibles y los suyos, con fecha y hora exacta y monto total.
- Tomar un pedido; queda marcado con su nombre.
- Cancelar la toma; el pedido se libera y muestra el último que lo tuvo.
- Cambiar el estado del pedido.
- Avisar al cliente por WhatsApp con un botón que deja el mensaje listo en cada cambio de estado; el panel marca los estados ya avisados.
- Avisar al administrador cuando haya una novedad o una devolución; el encargado no edita pedidos ni registra devoluciones.
- Ver cuánto ha ganado: suma de los totales de los pedidos que completó, menos devoluciones y reembolsos. Sin comisión ni porcentaje.

## Administrador

- Cargar, editar y desactivar productos; gestionar categorías, colores y tallas.
- Gestionar las tarifas de envío por ciudad.
- Ver todos los pedidos y quién los tomó.
- Editar los pedidos ya confirmados (solo el administrador; el encargado le avisa de las novedades).
- Registrar devoluciones y reembolsos, parciales o totales (solo el administrador; el encargado le avisa).
- Gestionar usuarios (roles `admin` y `encargado`); la clave temporal se cambia en el primer ingreso.
- Gestionar el banner del inicio.
- Ver el total de pedidos completados y el neto por encargado, para repartir los pagos. El admin solo reparte el dinero, no gana comisión.

## Fuera del MVP

- Fidelización y mensajes promocionales a clientes (solo se guarda el cliente desde el primer pedido, con su consentimiento).
- Descuentos mayoristas automáticos (por ahora se tratan con un asesor por WhatsApp).
- Tabla de medidas por talla.

## Pendientes

- Costo y tiempo de envío: se empieza con la tabla de tarifas por ciudad vacía, que se carga desde el panel. Investigación: no se encontró una API pública de cotización de Interrapidísimo; su tarifario publicado 2025-2026 venció el 13 de julio de 2026 y remiten al cotizador de su web. Opciones: (1) preguntar a Interrapidísimo por una cuenta empresarial o API; (2) evaluar mipaquete.com, que tiene alianza con Interrapidísimo y contraentrega (falta confirmar su API y costos); (3) seguir con la tabla manual y un promedio por ciudad.
- Datos personales: se anonimizan a los 2 años sin pedidos.
