import { PrismaClient } from "@prisma/client";
const prisma = new PrismaClient();

async function main() {
  // Usuário demo (email é UNIQUE no schema)
  let user = await prisma.user.findUnique({ where: { email: "demo@insights.dev" } });
  if (!user) {
    user = await prisma.user.create({
      data: { email: "demo@insights.dev", name: "Demo" },
    });
    console.log("User criado:", user.email);
  } else {
    console.log("User já existia:", user.email);
  }

  // Cliente demo (email é UNIQUE no schema)
  let client = await prisma.client.findUnique({ where: { email: "cliente@demo.dev" } });
  if (!client) {
    client = await prisma.client.create({
      data: { name: "Cliente Demo", email: "cliente@demo.dev" },
    });
    console.log("Client criado:", client.email);
  } else {
    console.log("Client já existia:", client.email);
  }

  // Projeto piloto (caso "name" NÃO seja unique, usamos findFirst)
  let project = await prisma.project.findFirst({ where: { name: "Projeto Piloto" } });
  if (!project) {
    project = await prisma.project.create({
      data: { name: "Projeto Piloto", clientId: client.id, ownerId: user.id },
    });
    console.log("Project criado:", project.name);
  } else {
    console.log("Project já existia:", project.name);
  }
}

main()
  .then(() => console.log("Seed OK"))
  .catch((e) => {
    console.error("Seed ERRO:", e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
