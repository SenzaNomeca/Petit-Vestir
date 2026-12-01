# Flujo del pedido

Pago contra entrega. No hay pasarela de pago.

```mermaid
flowchart TD
    A[Cliente arma el pedido] --> B[Pedido registrado: disponible]
    B --> N[Cliente puede enviar su pedido por WhatsApp al negocio]
    B --> C[Encargado toma el pedido: en_proceso]
    C --> D{¿Sigue con el pedido?}
    D -- Cancela la toma --> B
    D -- Sigue --> E[Envío: enviado]
    E --> F[Entrega y cobro contra entrega: completado]
    F --> G{¿Devolución? La registra el admin}
    G -- Total --> H[devuelto]
    G -- Parcial --> I[Sigue completado + registro en devolucion]
    B -- El pedido se cae --> X[cancelado]
    C -- El pedido se cae --> X
```

## Estados

| Estado | Significado |
|---|---|
| `disponible` | Pedido recién hecho o liberado; ningún encargado lo tiene. |
| `en_proceso` | Un encargado lo tomó y queda marcado con su nombre. |
| `enviado` | Despachado al cliente. |
| `completado` | Entregado y cobrado contra entrega. Cuenta para lo ganado. |
| `cancelado` | El pedido se cayó antes de entregarse; no hubo dinero de por medio. |
| `devuelto` | Se entregó y el cliente lo devolvió completo. No cuenta para lo ganado. |

Los reembolsos parciales no cambian el estado: el pedido sigue `completado` y se registra en la tabla `devolucion`.

## Reglas

- Solo el encargado que tomó un pedido puede cancelar la toma. Al hacerlo el pedido vuelve a `disponible` y muestra quién fue el último que lo tuvo.
- Los avisos al cliente son manuales por WhatsApp. En la página de pedido recibido, el cliente tiene un botón que abre WhatsApp hacia el negocio con su pedido ya escrito. En cada cambio de estado (tomado, enviado con guía, completado), el encargado tiene un botón que abre WhatsApp hacia el cliente con el mensaje listo; solo falta enviarlo. El panel marca los estados ya avisados. Si el cliente no tiene WhatsApp, el panel muestra su teléfono para llamarlo.
- Antes de hacer el pedido el cliente ingresa su número de documento (CC), su dirección y, opcionalmente, un comentario (dirección, talla u otra novedad).
- El cliente no edita el pedido una vez hecho; si hay novedades, se comunica con el negocio antes del envío.
- Solo el administrador edita un pedido ya confirmado. Si el encargado detecta una novedad, le avisa al administrador.
- Solo el administrador registra devoluciones y reembolsos (parciales o totales). El encargado le avisa.
- Cada pedido guarda fecha y hora exacta de creación y su monto total.
- El cliente ve su pedido solo con el enlace de confirmación (código aleatorio largo), nunca por el número del pedido.
- A los 2 años sin pedidos, los datos personales del cliente se anonimizan; los pedidos y las ganancias se conservan.
