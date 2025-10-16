export const dynamic = 'force-dynamic';
import { prisma } from '@/lib/db';

export default async function Home() {
  const users    = await prisma.user.count().catch(() => 0);
  const clients  = await prisma.client.count().catch(() => 0);
  const projects = await prisma.project.count().catch(() => 0);

  return (
    <main style={{padding: 24, fontFamily: 'sans-serif'}}>
      <h1>Insights CRM 🚀</h1>
      <p>Deploy no Railway OK. Dados no Postgres (via Prisma):</p>
      <ul>
        <li>Users: {users}</li>
        <li>Clients: {clients}</li>
        <li>Projects: {projects}</li>
      </ul>
      <p><a href="/api/counts" target="_blank" rel="noreferrer">Ver JSON (api/counts)</a></p>
      <p><a href="/api/auth/signin">Login (NextAuth)</a></p>
    </main>
  );
}
