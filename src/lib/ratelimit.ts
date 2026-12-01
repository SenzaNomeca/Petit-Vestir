import { Ratelimit } from "@upstash/ratelimit";
import { Redis } from "@upstash/redis";

const redis =
  process.env.UPSTASH_REDIS_REST_URL && process.env.UPSTASH_REDIS_REST_TOKEN
    ? new Redis({
        url: process.env.UPSTASH_REDIS_REST_URL,
        token: process.env.UPSTASH_REDIS_REST_TOKEN,
      })
    : null;

type Ventana = Parameters<typeof Ratelimit.slidingWindow>[1];

function crear(prefijo: string, maximo: number, ventana: Ventana) {
  if (!redis) return null;
  return new Ratelimit({
    redis,
    prefix: `pv:${prefijo}`,
    limiter: Ratelimit.slidingWindow(maximo, ventana),
  });
}

const loginPorCuenta = crear("login-cuenta", 5, "15 m");
const loginPorIp = crear("login-ip", 20, "15 m");
const cambioPassword = crear("cambio-password", 5, "15 m");



async function evaluar(limitador: Ratelimit | null, clave: string) {
  if (!limitador) {
    // Sin Redis: en desarrollo se deja pasar; en producción se bloquea (falla cerrado).
    return { ok: process.env.NODE_ENV !== "production", segundos: 60 };
  }
  try {
    const r = await limitador.limit(clave);
    return { ok: r.success, segundos: Math.max(1, Math.ceil((r.reset - Date.now()) / 1000)) };
  } catch {
    return { ok: false, segundos: 60 };
  }
}

export async function limitarLogin(ip: string, email: string) {
  const porIp = await evaluar(loginPorIp, ip);
  if (!porIp.ok) return porIp;
  return evaluar(loginPorCuenta, `${ip}:${email}`);
}

export async function limitarCambioPassword(usuarioId: string) {
  return evaluar(cambioPassword, usuarioId);
}
