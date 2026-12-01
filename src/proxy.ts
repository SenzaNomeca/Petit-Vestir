import NextAuth from "next-auth";
import { NextResponse } from "next/server";
import authConfig from "@/lib/auth.config";

const { auth } = NextAuth(authConfig);

// Primera barrera: la sesión. Cada route handler vuelve a comprobar permisos (exigirUsuario).
export default auth((req) => {
  const { pathname } = req.nextUrl;
  const esApi = pathname.startsWith("/api/");
  const esLogin = pathname === "/panel/login";
  const esCambio =
    pathname === "/panel/cambiar-password" || pathname === "/api/panel/cambiar-password";

  // La cookie pv_activa no tiene fecha: el navegador la borra al cerrarse.
  // Si hay sesión pero falta la marca, la sesión es de un navegador anterior y se descarta aquí, en el servidor.
  const marcada = req.cookies.get("pv_activa")?.value === "1";
  const sesion = marcada ? req.auth : null;
  const huerfana = Boolean(req.auth) && !marcada;

  const limpiar = (res: NextResponse) => {
    if (huerfana) {
      for (const c of req.cookies.getAll()) {
        if (c.name.includes("authjs.session-token")) {
          res.cookies.set({
            name: c.name,
            value: "",
            maxAge: 0,
            path: "/",
            secure: c.name.startsWith("__Secure-"),
          });
        }
      }
    }
    return res;
  };

  const rechazar = (estado: 401 | 403, destino: string) =>
    limpiar(
      esApi
        ? NextResponse.json({ error: estado === 401 ? "No autenticado" : "Sin permiso" }, { status: estado })
        : NextResponse.redirect(new URL(destino, req.nextUrl)),
    );

  if (!sesion) return esLogin ? limpiar(NextResponse.next()) : rechazar(401, "/panel/login");

  if (sesion.user.debeCambiarPassword && !esCambio) return rechazar(403, "/panel/cambiar-password");
  if (esLogin) return NextResponse.redirect(new URL("/panel/pedidos", req.nextUrl));

  const esAdmin = pathname.startsWith("/panel/admin") || pathname.startsWith("/api/panel/admin");
  if (esAdmin && sesion.user.rol !== "admin") return rechazar(403, "/panel/pedidos");

  return NextResponse.next();
});

export const config = { matcher: ["/panel/:path*", "/api/panel/:path*"] };