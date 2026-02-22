import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下範本：', async function (this: CustomWorld, table: DataTable) {
  const defaultAuthor = await this.prisma.user.upsert({
    where: { username: '__default_author__' },
    update: {},
    create: { username: '__default_author__', email: 'default@test.com', slug: 'default-author', displayName: 'Default Author', passwordHash: 'hash', roles: ['ADMINISTRATOR'] },
  });
  for (const row of table.hashes()) {
    const post = await this.prisma.post.create({
      data: {
        authorId: defaultAuthor.id,
        title: row['title'] ?? row['slug'],
        slug: row['slug'],
        status: ((row['status'] ?? 'PUBLISH').toUpperCase()) as any,
        type: 'WP_TEMPLATE' as any,
        content: row['content'] ?? '',
        excerpt: row['description'] ?? '',
      },
    });
    this.ids.set(row['id'], post.id);

    // Store PostMeta for compound ID and additional template fields
    const metaEntries: { metaKey: string; metaValue: string }[] = [
      { metaKey: '_wp_template_id', metaValue: row['id'] },
    ];
    if (row['theme']) metaEntries.push({ metaKey: '_template_theme', metaValue: row['theme'] });
    if (row['source']) metaEntries.push({ metaKey: '_template_source', metaValue: row['source'] });
    if (row['origin']) metaEntries.push({ metaKey: '_template_origin', metaValue: row['origin'] });
    if (row['wp_id']) metaEntries.push({ metaKey: '_template_wp_id', metaValue: row['wp_id'] });
    if (row['has_theme_file'] !== undefined && row['has_theme_file'] !== '')
      metaEntries.push({ metaKey: '_template_has_theme_file', metaValue: row['has_theme_file'] });
    if (row['is_custom'] !== undefined && row['is_custom'] !== '')
      metaEntries.push({ metaKey: '_template_is_custom', metaValue: row['is_custom'] });
    if (row['area']) metaEntries.push({ metaKey: '_template_area', metaValue: row['area'] });
    if (row['post_type'])
      metaEntries.push({ metaKey: '_template_post_type', metaValue: row['post_type'] });

    for (const entry of metaEntries) {
      await this.prisma.postMeta.create({
        data: { postId: post.id, ...entry },
      });
    }
  }
});
