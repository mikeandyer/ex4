import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

const STATUS_MAP: Record<string, string> = {
  publish: 'PUBLISH',
  draft: 'DRAFT',
  pending: 'PENDING',
  trash: 'TRASH',
};

Given('系統中有以下導覽選單（Navigation）：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  const firstUser = await this.prisma.user.findFirst();
  const authorId = firstUser?.id ?? (this.ids.values().next().value as string);
  if (!authorId) throw new Error('No user exists');
  for (const row of rows) {
    const navIdRef = row['navId'] ?? row['key'] ?? row['id'] ?? row['slug'];
    const title = row['title'] ?? row['name'] ?? 'Nav';
    const statusStr = (row['status'] ?? 'publish').toLowerCase();
    const status = (STATUS_MAP[statusStr] ?? 'PUBLISH') as 'PUBLISH' | 'DRAFT';
    const explicitId = navIdRef ? postRefToUuid(navIdRef) : crypto.randomUUID();
    let slug = (row['slug'] ?? `nav-${navIdRef}`).toLowerCase();
    for (let i = 2; ; i++) {
      const conflict = await this.prisma.post.findUnique({
        where: { slug_type: { slug, type: 'WP_NAVIGATION' } },
      });
      if (!conflict || conflict.id === explicitId) break;
      slug = `${(row['slug'] ?? `nav-${navIdRef}`).toLowerCase()}-${i}`;
    }
    await this.prisma.post.upsert({
      where: { id: explicitId },
      update: { title, slug, status },
      create: {
        id: explicitId,
        authorId,
        title,
        slug,
        type: 'WP_NAVIGATION',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
        status,
      },
    });
    if (navIdRef) this.ids.set(navIdRef, explicitId);
  }
});
