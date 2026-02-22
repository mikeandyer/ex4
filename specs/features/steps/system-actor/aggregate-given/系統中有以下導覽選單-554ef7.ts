import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

Given('系統中有以下導覽選單：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  const firstUser = await this.prisma.user.findFirst();
  const authorId = firstUser?.id ?? (this.ids.values().next().value as string);
  if (!authorId) throw new Error('No user exists');

  for (const row of rows) {
    const navIdRef = row['key'] ?? row['id'] ?? row['slug'];
    const title = row['title'] ?? row['name'] ?? 'Nav';
    const slug = row['slug'] ?? `nav-${navIdRef}`.toLowerCase();
    const explicitId = navIdRef ? postRefToUuid(navIdRef) : crypto.randomUUID();

    const nav = await this.prisma.post.upsert({
      where: { id: explicitId },
      update: { title, slug },
      create: {
        id: explicitId,
        authorId,
        title,
        slug,
        type: 'WP_NAVIGATION',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
      },
    });
    if (navIdRef) this.ids.set(navIdRef, nav.id);
  }
});
