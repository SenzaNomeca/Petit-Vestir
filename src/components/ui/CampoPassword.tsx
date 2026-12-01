"use client";

import { useState } from "react";

type Props = {
  etiqueta: string;
  name: string;
  autoComplete: string;
  disabled?: boolean;
};

export default function CampoPassword({ etiqueta, name, autoComplete, disabled }: Props) {
  const [visible, setVisible] = useState(false);
  return (
    <label className="block space-y-1.5 text-sm font-medium">
      {etiqueta}
      <span className="relative block">
        <input 
          name={name}
          disabled={disabled}
          type={visible ? "text" : "password"}
          autoComplete={autoComplete}
          className="w-full rounded-2xl border border-lila/60 bg-white py-3 pl-4 pr-24 text-ciruela outline-none transition focus:border-lila-fuerte focus:ring-4 focus:ring-lila/30 disabled:opacity-60"        />
        <button
          type="button"
          onClick={() => setVisible((v) => !v)}
          aria-pressed={visible}
          disabled={disabled}
          className="absolute right-3 top-1/2 -translate-y-1/2 rounded-lg px-2 py-1 text-xs font-bold text-lila-fuerte hover:bg-lila/20"
        >
          {visible ? "Ocultar" : "Mostrar"}
        </button>
      </span>
    </label>
  );
}