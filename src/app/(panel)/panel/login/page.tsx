import type { Metadata } from "next";
import FormularioLogin from "@/components/panel/FormularioLogin";

export const metadata: Metadata = { title: "Entrar al panel", robots: { index: false } };

export default function Pagina() {
  return (
    <main className="flex min-h-dvh items-center justify-center px-4 py-10">
      <section className="w-full max-w-sm">
        <h1 className="text-center font-titulo text-3xl font-bold text-lila-fuerte">Petit Vestir</h1>
        <p className="mt-1 text-center text-sm">Panel de pedidos</p>
        <div className="mx-auto my-5 h-px w-24 bg-gradient-to-r from-[#F4F4F8] via-[#B7B8C4] to-[#E6E6EC]" />
        <div className="rounded-[1.75rem] border border-lila/30 bg-white p-6 shadow-[0_8px_30px_rgba(126,91,191,0.10)]">
          <FormularioLogin />
        </div>
      </section>
    </main>
  );
}
