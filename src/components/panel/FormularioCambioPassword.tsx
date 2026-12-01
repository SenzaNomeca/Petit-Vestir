"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import Aviso from "@/components/ui/Aviso";
import CampoPassword from "@/components/ui/CampoPassword";

function formato(s: number) {
  const m = Math.floor(s / 60);
  return m > 0 ? `${m} min ${s % 60} s` : `${s} s`;
}

export default function FormularioCambioPassword() {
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
    const actual = String(datos.get("actual") ?? "");
    const nueva = String(datos.get("nueva") ?? "");
    const confirmar = String(datos.get("confirmar") ?? "");

    if (!actual || !nueva || !confirmar) {
      setError("Completa los tres campos.");
      return;
    }
    if (nueva.length < 12) {
      setError("La contraseña nueva debe tener al menos 12 caracteres.");
      return;
    }
    if (nueva !== confirmar) {
      setError("Las contraseñas nuevas no coinciden.");
      return;
    }
    if (nueva === actual) {
      setError("La contraseña nueva debe ser distinta a la actual.");
      return;
    }

    setCargando(true);
    try {
      const res = await fetch("/api/panel/cambiar-password", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ actual, nueva, confirmar }),
      });
      if (!res.ok) {
        const cuerpo = await res.json().catch(() => null);
        if (res.status === 429) {
          const t = Date.now();
          setAhora(t);
          setHasta(t + (Number(cuerpo?.segundos) || 60) * 1000);
        } else {
          setError(cuerpo?.error ?? "No pudimos cambiar la contraseña. Inténtalo de nuevo.");
        }
        setCargando(false);
        return;
      }
      setExito(true);
      setTimeout(() => {
        router.replace("/panel/pedidos");
        router.refresh();
      }, 1500);
    } catch {
      setError("No pudimos conectar. Revisa tu internet e inténtalo de nuevo.");
      setCargando(false);
    }
  }

  return (
    <form onSubmit={enviar} noValidate className="space-y-4">
      <CampoPassword etiqueta="Contraseña actual" name="actual" autoComplete="current-password" disabled={bloqueado} />
      <CampoPassword etiqueta="Contraseña nueva (mínimo 12 caracteres)" name="nueva" autoComplete="new-password" disabled={bloqueado} />
      <CampoPassword etiqueta="Repite la contraseña nueva" name="confirmar" autoComplete="new-password" disabled={bloqueado} />
      {bloqueado && (
        <Aviso tipo="error">Demasiados intentos. Podrás intentarlo de nuevo en {formato(restante)}.</Aviso>
      )}
      {error && <Aviso tipo="error">{error}</Aviso>}
      {exito && <Aviso tipo="exito">Contraseña guardada. Te llevamos al panel…</Aviso>}
      <button type="submit" disabled={cargando || exito || bloqueado} className="w-full rounded-2xl bg-lila-fuerte px-4 py-3 font-titulo font-bold text-white transition hover:brightness-110 disabled:opacity-60">
        {cargando ? "Guardando…" : bloqueado ? `Espera ${formato(restante)}` : "Guardar contraseña"}
      </button>
    </form>
  );
}