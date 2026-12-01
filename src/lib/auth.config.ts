import type { NextAuthConfig } from "next-auth";

// Parte de Auth.js que no toca la base de datos: la usa también proxy.ts.
export default {
  providers: [],
  session: { strategy: "jwt", maxAge: 60 * 30}, // 30 minutos
  pages: { signIn: "/panel/login" },
  callbacks: {
    jwt({ token, user }) {
      if (user) {
        token.id = user.id as string;
        token.rol = user.rol;
        token.debeCambiarPassword = user.debeCambiarPassword;
      }
      return token;
    },
    session({ session, token }) {
      session.user.id = token.id;
      session.user.rol = token.rol;
      session.user.debeCambiarPassword = token.debeCambiarPassword;
      return session;
    },
  },
} satisfies NextAuthConfig;
