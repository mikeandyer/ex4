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

Given('系統中有以下文章：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    const postIdRef = row['postId'] ?? row['id'];
    const authorName = row['author'];
    const authorId = authorName ? (this.ids.get(authorName) ?? authorName) : (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No user exists');

    const status = row['status'] ? (STATUS_MAP[row['status'].toLowerCase()] ?? 'DRAFT') : 'DRAFT';
    const title = row['title'] ?? 'Post';
    const slug = row['slug'] ?? `post-${postIdRef}`.toLowerCase();
    const categoriesRaw = row['categories'];
    const categories = categoriesRaw && categoriesRaw !== '空' ? categoriesRaw.split(',').map((s) => s.trim()) : [];
    const sticky = row['sticky'] === 'true' || row['sticky'] === true;

    const explicitId = postIdRef ? postRefToUuid(postIdRef) : crypto.randomUUID();

    const post = await this.prisma.post.upsert({
      where: { id: explicitId },
      update: { authorId, status: status as any, title, slug, sticky },
      create: {
        id: explicitId,
        authorId,
        title,
        slug,
        status: status as any,
        type: 'POST',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
        sticky,
      },
    });

    if (postIdRef) this.ids.set(postIdRef, post.id);

    for (const catRef of categories) {
      const termId = this.ids.get(catRef) ?? catRef;
      await this.prisma.termRelationship.upsert({
        where: { postId_termId: { postId: post.id, termId } },
        update: {},
        create: { postId: post.id, termId, sortOrder: 0 },
      });
    }
  }
});
