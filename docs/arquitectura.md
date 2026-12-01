# Arquitectura

## Stack

- Next.js (App Router) con TypeScript, desplegado en Vercel.
- Prisma como ORM.
- PostgreSQL gratuito en Neon.
- Auth.js con correo y contraseña para el panel.
- Cloudinary para las imágenes de los productos.
- Upstash Redis (plan gratis) como almacén del límite de peticiones.
- Contraseñas con `@node-rs/argon2` (binarios precompilados, funciona bien en Windows y Vercel).
- Rutas API (route handlers de Next.js en `app/api/`) en lugar de server actions.

## Tipo de arquitectura

No es MVC puro: es una **arquitectura en capas** que conserva la Vista y el Controlador del MVC y divide el Modelo en servicios y repositorios.

```
Vista (app/, components) → Controlador (app/api, route handlers) → Servicio (services) → Repositorio (repositories) → Prisma → BD
```

| MVC clásico | Aquí |
|---|---|
| Vista | `app/` (páginas) y `components/` |
| Controlador | `app/api/**/route.ts` (route handlers): reciben, validan y delegan |
| Modelo | `services/` (reglas de negocio) y `repositories/` (acceso a datos con Prisma) |

Prisma solo devuelve datos, sin métodos ni reglas, por eso la lógica de negocio vive en los servicios.

## Reglas de las capas

- Cada capa solo llama a la siguiente; ninguna se salta a otra.
- Solo `repositories/` importa Prisma.
- Las páginas no tocan Prisma: llaman a servicios (en el servidor) o a la API (desde el navegador).
- La validación de entrada va en `validators/` (zod) y se usa desde los route handlers.

## Estructura de carpetas

```
petit-vestir/
├── prisma/
│   ├── schema.prisma            # fuente de verdad del esquema (se traduce del SQL v5)
│   ├── migrations/              # incluye SQL manual para lo que Prisma no cubre
│   ├── data/colombia.json       # departamentos y municipios (DANE/DIVIPOLA): 33 y 1122
│   └── seed.ts                  # departamentos, ciudades y admin inicial (ADMIN_EMAIL / ADMIN_PASSWORD; cambia la clave al primer ingreso)
├── docs/
│   ├── flujo-pedido.md
│   ├── funcionalidades.md
│   ├── arquitectura.md
│   ├── base-de-datos.md
│   └── esquema.sql
├── src/
│   ├── app/                     # VISTA (páginas) y CONTROLADOR (api/)
│   │   ├── (tienda)/
│   │   │   ├── page.tsx                     # inicio
│   │   │   ├── catalogo/page.tsx
│   │   │   ├── catalogo/[slug]/page.tsx     # detalle del vestido
│   │   │   ├── pedido/page.tsx              # datos, documento, dirección, comentario, envío
│   │   │   └── pedido/[codigo]/page.tsx     # pedido recibido (por codigo_publico, nunca por id)
│   │   ├── (panel)/panel/
│   │   │   ├── login/page.tsx
│   │   │   ├── pedidos/page.tsx             # disponibles y míos
│   │   │   ├── pedidos/[id]/page.tsx
│   │   │   ├── ganancias/page.tsx           # lo del encargado
│   │   │   └── admin/
│   │   │       ├── productos/
│   │   │       ├── categorias/
│   │   │       ├── tarifas-envio/
│   │   │       ├── usuarios/
│   │   │       └── ganancias/page.tsx       # total por encargado
│   │   ├── api/                         # CONTROLADOR (route handlers): reciben, validan y delegan
│   │   │   ├── pedidos/route.ts             # crear pedido (público)
│   │   │   ├── panel/pedidos/               # encargado: tomar, cancelar toma, cambiar estado · admin: editar pedido, registrar devolución
│   │   │   ├── productos/
│   │   │   └── auth/[...nextauth]/route.ts
│   │   └── layout.tsx
│   ├── services/                # lógica de negocio
│   │   ├── pedido.service.ts            # crear pedido, tomar, cancelar toma, completar, devolver
│   │   ├── ganancia.service.ts
│   │   ├── envio.service.ts             # cotización por ciudad (hoy tabla, luego API)
│   │   └── notificacion.service.ts      # mensajes de WhatsApp listos por estado y registro de avisos
│   ├── repositories/            # MODELO: único lugar que usa Prisma
│   │   ├── pedido.repository.ts
│   │   ├── producto.repository.ts
│   │   ├── cliente.repository.ts
│   │   └── usuario.repository.ts
│   ├── validators/              # esquemas zod (pedido, producto, login)
│   ├── components/
│   │   ├── ui/
│   │   ├── tienda/
│   │   ├── panel/
│   │   └── BotonWhatsapp.tsx            # flotante, en el layout raíz
│   ├── lib/
│   │   ├── prisma.ts
│   │   ├── auth.ts
│   │   ├── cloudinary.ts
│   │   └── whatsapp.ts                  # arma los enlaces wa.me con el mensaje listo
│   └── proxy.ts                 # protege /panel y /panel/admin por rol (Next.js 16: proxy.ts reemplaza a middleware.ts)
├── .env.example
└── package.json
```

## Ejemplo de las capas

```ts
// repositories/pedido.repository.ts
import { prisma } from "@/lib/prisma";

export const pedidoRepository = {
  listarDisponibles: () =>
    prisma.pedido.findMany({
      where: { estado: "disponible" },
      orderBy: { creado_en: "desc" },
    }),
};
```

```ts
// services/pedido.service.ts
import { pedidoRepository } from "@/repositories/pedido.repository";

export async function pedidosParaElPanel() {
  return pedidoRepository.listarDisponibles();
}
```

## Notas sobre Prisma

Hay cosas del esquema SQL que Prisma no cubre de forma nativa y se agregan en una migración SQL manual:

- El índice único parcial de `pedido_asignacion` (una sola asignación abierta por pedido).
- Las columnas generadas `pedido.total` y `pedido_item.subtotal`.
- El inicio de la secuencia del pedido en 1872 (`ALTER SEQUENCE pedido_id_seq RESTART WITH 1872`).
- El índice parcial `idx_cliente_anonimizable` y todos los `CHECK` del SQL.

La vista `v_ganancia_por_usuario` se consulta con `$queryRaw`.

## Seguridad y rendimiento

- **Enlace del pedido:** `codigo_publico` aleatorio de 128 bits; las consultas fallidas cuentan para el límite de peticiones (Upstash).
- **Base de datos:** solo el servidor la toca (nunca el navegador); usuario con permisos mínimos; `sslmode=require`; credenciales solo en variables de entorno de Vercel; cédula cifrada en la app.
- **Neon (plan gratis):** suspende el cómputo a los 5 minutos sin consultas y no se puede desactivar; un pinger gastaría las 100 CU-horas del mes, así que no se usa. El catálogo y el inicio se sirven en caché (ISR) para que quien navega no toque la BD; solo el primer pedido tras un rato inactivo tarda un poco más. Si el negocio lo justifica, el plan Launch permite desactivar la suspensión.
- **Cron diario de Vercel:** anonimización de clientes con más de 2 años sin pedidos.
