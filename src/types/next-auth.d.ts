import "next-auth";
import "next-auth/jwt";

type Rol = "admin" | "encargado";

declare module "next-auth" {
  interface User {
    rol: Rol;
    debeCambiarPassword: boolean;
  }
  interface Session {
    user: {
      id: string;
      rol: Rol;
      debeCambiarPassword: boolean;
    } & import("next-auth").DefaultSession["user"];
  }
}

declare module "next-auth/jwt" {
  interface JWT {
    id: string;
    rol: Rol;
    debeCambiarPassword: boolean;
  }
}
