import { PrismaClient } from "@prisma/client";
import bcrypt from "bcryptjs";

const prisma = new PrismaClient();

async function main() {
  const passwordHash = await bcrypt.hash("Insights123@", 10);

  // USER (único por email)
  const user = await prisma.user.upsert({
    where: { email: "demo@insights.dev" },
    update: {},
    create: {
      email: "demo@insights.dev",
      name: "Demo",
      password: passwordHash,
      role: "user",
    },
  });

  // CLIENT (único por email)
  const client = await prisma.client.upsert({
    where: { email: "cliente@demo.dev" },
    update: {},
    create: {
      name: "Cliente Demo",
      email: "cliente@demo.dev",
    },
  });

  // PROJECT (cria se não existir)
  const existing = await prisma.project.findFirst({ where: { name: "Projeto Piloto" } });
  if (!existing) {
    await prisma.project.create({
      data: { name: "Projeto Piloto", clientId: client.id, ownerId: user.id },
    });
  }

  console.log("Seed OK");
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(async () => { await prisma.$disconnect(); });
