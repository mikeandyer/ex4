import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT',
  publish: 'PUBLISH',
  future: 'FUTURE',
  pending: 'PENDING',
  private: 'PRIVATE',
  trash: 'TRASH',
};

Given('系統中有以下頁面：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    const pageIdRef = row['pageId'] ?? row['id'] ?? row['key'];
    const authorName = row['作者'] ?? row['author'];
    const authorId = authorName
      ? (this.ids.get(authorName) ?? authorName)
      : (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No user exists');

    const status = row['status'] ? (STATUS_MAP[row['status'].toLowerCase()] ?? 'DRAFT') : 'DRAFT';
    const title = row['title'] ?? 'Page';
    const slug = row['slug'] ?? `page-${pageIdRef}`.toLowerCase();
    const parentRef = row['parent'];
    const menuOrder = row['menu_order'] ? parseInt(String(row['menu_order']), 10) : 0;
    const content = row['content'] ?? '';
    const password = row['password'] ?? null;

    const explicitId = pageIdRef ? postRefToUuid(pageIdRef) : crypto.randomUUID();
    const parentId = parentRef ? (this.ids.get(parentRef) ?? parentRef) : null;

    const page = await this.prisma.post.upsert({
      where: { id: explicitId },
      update: {
        authorId,
        status: status as any,
        title,
        slug,
        parentId,
        menuOrder,
        content,
        password,
      },
      create: {
        id: explicitId,
        authorId,
        title,
        slug,
        status: status as any,
        type: 'PAGE',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
        parentId,
        menuOrder,
        content,
        password,
      },
    });

    if (pageIdRef) this.ids.set(pageIdRef, page.id);
  }
});
