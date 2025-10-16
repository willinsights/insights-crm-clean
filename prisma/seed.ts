import { PrismaClient } from "@prisma/client";
import bcrypt from "bcryptjs";

const prisma = new PrismaClient();

async function main() {
  // 1) Usuário demo (com senha)
  const passwordHash = await bcrypt.hash("Insights123@", 10);
  await prisma.user.upsert({
    where: { email: "demo@insights.dev" },
    update: {},
    create: {
      email: "demo@insights.dev",
      name: "Demo",
      password: passwordHash,
      role: "user",
    },
  });

  // 2) Cliente demo (único por e-mail)
  await prisma.client.upsert({
    where: { email: "cliente@demo.dev" },
    update: {},
    create: {
      name: "Cliente Demo",
      email: "cliente@demo.dev",
    },
  });

  // 3) Projeto demo (NÃO usa clientId/ownerId; usa 'client' como string)
  const existing = await prisma.project.findFirst({
    where: { name: "Projeto Piloto" },
  });

  if (!existing) {
    await prisma.project.create({
      data: {
        name: "Projeto Piloto",
        client: "Cliente Demo",          // <- seu schema usa 'client' (string)
        // description, status, budget etc. são opcionais; omitimos para evitar erro
      },
    });
  }

  console.log("Seed OK");
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
