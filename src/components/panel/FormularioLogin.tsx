"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { signIn } from "next-auth/react";
import Aviso from "@/components/ui/Aviso";
import CampoPassword from "@/components/ui/CampoPassword";

function formato(s: number) {
  const m = Math.floor(s / 60);
  return m > 0 ? `${m} min ${s % 60} s` : `${s} s`;
}

export default function FormularioLogin() {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);
  const [exito, setExito] = useState(false);
  const [cargando, setCargando] = useState(false);
  const [hasta, setHasta] = useState<number | null>(null);
  const [ahora, setAhora] = useState(0);

  useEffect(() => {
    if (hasta === null) return;
    const id = setInterval(() => {
      const t = Date.now();
      setAhora(t);
      if (t >= hasta) clearInterval(id);
    }, 1000);
    return () => clearInterval(id);
  }, [hasta]);

  const restante = hasta === null ? 0 : Math.max(0, Math.ceil((hasta - ahora) / 1000));
  const bloqueado = restante > 0;

  async function enviar(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (bloqueado) return;
    setError(null);
    const datos = new FormData(e.currentTarget);
    const email = String(datos.get("email") ?? "").trim();
    const password = String(datos.get("password") ?? "");

    if (!email || !password) {
      setError("Escribe tu correo y tu contraseña.");
      return;
    }

    setCargando(true);
    try {
      const res = await signIn("credentials", { email, password, redirect: false });
      if (!res || res.error) {
        if (res?.code?.startsWith("limite")) {
          const t = Date.now();
          setAhora(t);
          setHasta(t + (Number(res.code.split(":")[1]) || 60) * 1000);
        } else {
          setError("Correo o contraseña incorrectos.");
        }
        setCargando(false);
        return;
      }
      document.cookie = "pv_activa=1; path=/; SameSite=Lax";
      setExito(true);
      router.replace("/panel/pedidos");
      router.refresh();
    } catch {
      setError("No pudimos conectar. Revisa tu internet e inténtalo de nuevo.");
      setCargando(false);
    }
  }

  return (
    <form onSubmit={enviar} noValidate className="space-y-4">
      <label className="block space-y-1.5 text-sm font-medium">
        Correo
        <input name="email" type="email" autoComplete="username" disabled={bloqueado} className="w-full rounded-2xl border border-lila/60 bg-white px-4 py-3 text-ciruela outline-none transition focus:border-lila-fuerte focus:ring-4 focus:ring-lila/30 disabled:opacity-60" />
      </label>
      <CampoPassword etiqueta="Contraseña" name="password" autoComplete="current-password" disabled={bloqueado} />
      {bloqueado && (
        <Aviso tipo="error">Demasiados intentos. Podrás intentarlo de nuevo en {formato(restante)}.</Aviso>
      )}
      {error && <Aviso tipo="error">{error}</Aviso>}
      {exito && <Aviso tipo="exito">Listo, entrando al panel…</Aviso>}
      <button type="submit" disabled={cargando || bloqueado} className="w-full rounded-2xl bg-lila-fuerte px-4 py-3 font-titulo font-bold text-white transition hover:brightness-110 disabled:opacity-60">
        {cargando ? "Entrando…" : bloqueado ? `Espera ${formato(restante)}` : "Entrar"}
      </button>
    </form>
  );
}