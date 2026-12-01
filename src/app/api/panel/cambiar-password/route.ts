import { NextResponse } from "next/server";
import { signIn } from "@/lib/auth";
import { limitarCambioPassword } from "@/lib/ratelimit";
import { exigirUsuario } from "@/lib/sesion";
import { usuarioService } from "@/services/usuario.service";
import { cambiarPasswordSchema } from "@/validators/login.validator";

export async function POST(req: Request) {
  const usuario = await exigirUsuario();
  if (!usuario) return NextResponse.json({ error: "No autenticado" }, { status: 401 });

  const limite = await limitarCambioPassword(usuario.id.toString());
  if (!limite.ok) {
    return NextResponse.json({ error: "Demasiados intentos.", segundos: limite.segundos }, { status: 429 });
  }
  const datos = cambiarPasswordSchema.safeParse(await req.json().catch(() => null));
  if (!datos.success) {
    return NextResponse.json({ error: datos.error.issues[0]?.message ?? "Datos no válidos" }, { status: 400 });
  }

  const resultado = await usuarioService.cambiarPassword(usuario.id, datos.data.actual, datos.data.nueva);
  if (!resultado.ok) {
    return NextResponse.json({ error: "La contraseña actual no es correcta" }, { status: 400 });
  }

  // Emite una sesión nueva ya sin la marca de "debe cambiar la contraseña".
  await signIn("credentials", { email: resultado.email, password: datos.data.nueva, redirect: false });
  return NextResponse.json({ ok: true });
}
