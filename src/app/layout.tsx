import type { Metadata } from "next";
import { DM_Sans, Quicksand } from "next/font/google";
import "./globals.css";

const quicksand = Quicksand({ subsets: ["latin"], variable: "--font-quicksand" });
const dmSans = DM_Sans({ subsets: ["latin"], variable: "--font-dm-sans" });

export const metadata: Metadata = {
  title: { default: "Petit Vestir", template: "%s · Petit Vestir" },
  description: "Vestidos para niñas, con pago contra entrega.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="es" className={`${quicksand.variable} ${dmSans.variable}`}>
      <body suppressHydrationWarning>{children}</body>  
    </html>
  );
}
