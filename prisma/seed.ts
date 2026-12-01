import { readFileSync } from "node:fs";
import { join } from "node:path";
import { hash } from "@node-rs/argon2";
import { prisma } from "../src/lib/prisma";

type Departamento = { nombre: string; ciudades: string[] };

async function sembrarUbicacion() {
  const datos: Departamento[] = JSON.parse(
    readFileSync(join(__dirname, "data", "colombia.json"), "utf-8"),
  );

  for (const d of datos) {
    const departamento = await prisma.departamento.upsert({
      where: { nombre: d.nombre },
      update: {},
      create: { nombre: d.nombre },
    });
    await prisma.ciudad.createMany({
      data: d.ciudades.map((nombre) => ({ departamento_id: departamento.id, nombre })),
      skipDuplicates: true,
    });
  }
  console.log(`Ubicación: ${datos.length} departamentos cargados.`);
}

async function sembrarAdmin() {
  const email = process.env.ADMIN_EMAIL?.trim().toLowerCase();
  const password = process.env.ADMIN_PASSWORD;
  if (!email || !password) throw new Error("Faltan ADMIN_EMAIL y ADMIN_PASSWORD.");
  if (password.length < 12) throw new Error("ADMIN_PASSWORD debe tener al menos 12 caracteres.");

  // No pisa la contraseña de un admin que ya existe.
  const existe = await prisma.usuario.findUnique({ where: { email } });
  if (existe) return console.log("Admin: ya existía, sin cambios.");

  await prisma.usuario.create({
    data: {
      nombre: "Administrador",
      email,
      password_hash: await hash(password),
      rol: "admin",
      debe_cambiar_password: true, // clave temporal: se cambia en el primer ingreso
    },
  });
  console.log("Admin creado; deberá cambiar la contraseña al ingresar.");
}

sembrarUbicacion()
  .then(sembrarAdmin)
  .catch((e) => {
    console.error(e);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
