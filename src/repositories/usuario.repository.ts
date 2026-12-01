import { prisma } from "@/lib/prisma";

export const usuarioRepository = {
  buscarPorEmail: (email: string) => prisma.usuario.findUnique({ where: { email } }),

  buscarPorId: (id: bigint) => prisma.usuario.findUnique({ where: { id } }),

  actualizarPassword: (id: bigint, passwordHash: string) =>
    prisma.usuario.update({
      where: { id },
      data: { password_hash: passwordHash, debe_cambiar_password: false },
    }),
};
