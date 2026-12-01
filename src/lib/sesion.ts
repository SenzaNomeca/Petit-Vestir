import { auth } from "./auth";
import { usuarioService } from "@/services/usuario.service";

type Rol = "admin" | "encargado";

// Para los route handlers: confirma sesión Y vuelve a leer al usuario en la base de datos
// (así una cuenta desactivada o con otro rol pierde acceso de inmediato, sin esperar a que venza el token).
export async function exigirUsuario(roles?: Rol[]) {
  const sesion = await auth();
  if (!sesion?.user?.id) return null;

  const usuario = await usuarioService.buscarActivoPorId(BigInt(sesion.user.id));
  if (!usuario) return null;
  if (roles && !roles.includes(usuario.rol)) return null;
  return usuario;
}
