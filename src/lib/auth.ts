import NextAuth, { CredentialsSignin } from "next-auth";
import Credentials from "next-auth/providers/credentials";
import authConfig from "./auth.config";
import { limitarLogin } from "./ratelimit";
import { usuarioService } from "@/services/usuario.service";
import { loginSchema } from "@/validators/login.validator";

class LimiteExcedido extends CredentialsSignin {
  constructor(segundos: number) {
    super();
    this.code = `limite:${segundos}`;
  }
}

export const { handlers, auth, signIn, signOut } = NextAuth({
  ...authConfig,
  providers: [
    Credentials({
      credentials: { email: {}, password: {} },
      async authorize(credenciales, request) {
        const datos = loginSchema.safeParse(credenciales);
        if (!datos.success) return null;

        const ip = request?.headers?.get("x-forwarded-for")?.split(",")[0]?.trim() ?? "desconocida";
        const resultado = await limitarLogin(ip, datos.data.email);
        if (!resultado.ok) throw new LimiteExcedido(resultado.segundos);

        return usuarioService.verificarCredenciales(datos.data.email, datos.data.password);
      },
    }),
  ],
});
