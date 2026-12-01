import { Suspense } from "react";
import BotonSalir from "@/components/panel/BotonSalir";
import { auth } from "@/lib/auth";

// Página temporal: solo confirma que el login funciona. Se reemplaza con el panel de pedidos.
async function Contenido() {
  const sesion = await auth();
  return (
    <>
    <main className="space-y-4 p-6">
      <p>
        Hola, {sesion?.user?.name} ({sesion?.user?.rol})
      </p>
      <BotonSalir />
    </main>
    </>
  );
}

export default function Pedidos() {
  return (
    <Suspense fallback={<main className="p-6">Cargando…</main>}>
      <Contenido />
    </Suspense>
  );
}