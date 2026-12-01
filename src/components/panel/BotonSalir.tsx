"use client";

import { signOut } from "next-auth/react";

export default function BotonSalir() {
  return (
    <button
      onClick={() => signOut({ redirectTo: "/panel/login" })}
      className="rounded-2xl border border-lila px-4 py-2 text-sm font-medium transition hover:bg-lila/20"
    >
      Cerrar sesión
    </button>
  );
}
