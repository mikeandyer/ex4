import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下區塊模板：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  const firstUser = await this.prisma.user.findFirst();
  const authorId = firstUser?.id ?? (this.ids.values().next().value as string);
  if (!authorId) throw new Error('No user exists');

  for (const row of rows) {
    const slug = row['slug'] ?? 'template';
    const typeStr = (row['type'] ?? 'template').toLowerCase();
    const postType = typeStr === 'part' ? 'WP_TEMPLATE_PART' : 'WP_TEMPLATE';

    let uniqueSlug = slug;
    for (let i = 2; ; i++) {
      const conflict = await this.prisma.post.findUnique({
        where: { slug_type: { slug: uniqueSlug, type: postType as any } },
      });
      if (!conflict) break;
      uniqueSlug = `${slug}-${i}`;
    }

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: slug,
        slug: uniqueSlug,
        status: 'PUBLISH',
        type: postType as any,
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
        content: '',
      },
    });
    this.ids.set(slug, post.id);
  }
});
