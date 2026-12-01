import { z } from "zod";

const email = z.string().trim().toLowerCase().pipe(z.email().max(254));

export const loginSchema = z.object({
  email,
  password: z.string().min(1).max(128),
});

export const cambiarPasswordSchema = z
  .object({
    actual: z.string().min(1, "Escribe tu contraseña actual").max(128),
    nueva: z
      .string()
      .min(12, "La nueva contraseña debe tener al menos 12 caracteres")
      .max(128, "La nueva contraseña es demasiado larga"),
    confirmar: z.string(),
  })
  .refine((d) => d.nueva === d.confirmar, {
    message: "Las contraseñas no coinciden",
    path: ["confirmar"],
  })
  .refine((d) => d.nueva !== d.actual, {
    message: "La nueva contraseña debe ser distinta a la actual",
    path: ["nueva"],
  });
