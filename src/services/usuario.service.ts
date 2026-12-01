import { hash, verify } from "@node-rs/argon2";
import { usuarioRepository } from "@/repositories/usuario.repository";

// Hash de mentira para gastar el mismo tiempo cuando el correo no existe (evita saber qué correos están registrados).
let hashFalso: Promise<string> | undefined;
const obtenerHashFalso = () => (hashFalso ??= hash("contrasena-inexistente-para-igualar-tiempos"));

const coincide = (hashGuardado: string, password: string) =>
  verify(hashGuardado, password).catch(() => false);

export const usuarioService = {
  async verificarCredenciales(email: string, password: string) {
    const usuario = await usuarioRepository.buscarPorEmail(email);

    if (!usuario || !usuario.activo) {
      await coincide(await obtenerHashFalso(), password);
      return null;
    }
    if (!(await coincide(usuario.password_hash, password))) return null;

    return {
      id: usuario.id.toString(),
      name: usuario.nombre,
      email: usuario.email,
      rol: usuario.rol,
      debeCambiarPassword: usuario.debe_cambiar_password,
    };
  },

  async buscarActivoPorId(id: bigint) {
    const usuario = await usuarioRepository.buscarPorId(id);
    return usuario && usuario.activo ? usuario : null;
  },

  async cambiarPassword(id: bigint, actual: string, nueva: string) {
    const usuario = await this.buscarActivoPorId(id);
    if (!usuario) return { ok: false as const, motivo: "no_autorizado" as const };
    if (!(await coincide(usuario.password_hash, actual))) {
      return { ok: false as const, motivo: "actual_incorrecta" as const };
    }
    await usuarioRepository.actualizarPassword(id, await hash(nueva));
    return { ok: true as const, email: usuario.email };
  },
};
