type Props = { tipo: "error" | "exito"; children: React.ReactNode };

export default function Aviso({ tipo, children }: Props) {
  const estilo = tipo === "error" ? "bg-rosa" : "bg-menta";
  return (
    <p role={tipo === "error" ? "alert" : "status"} className={`rounded-2xl px-4 py-3 text-sm ${estilo}`}>
      {children}
    </p>
  );
}