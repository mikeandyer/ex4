import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下媒體：', async function (this: CustomWorld, table: DataTable) {
  const statusMap: Record<string, string> = {
    inherit: 'INHERIT', trash: 'TRASH', private: 'PRIVATE', publish: 'PUBLISH',
  };

  const rows = table.hashes();
  for (const row of rows) {
    let authorId = row['author'] ? this.ids.get(row['author']) : this.ids.values().next().value as string | undefined;
    if (!authorId) {
      const authorName = row['author'] ?? 'system';
      const authorUser = await this.prisma.user.upsert({
        where: { username: authorName },
        update: {},
        create: {
          username: authorName,
          email: `${authorName.toLowerCase()}@test.com`,
          slug: authorName.toLowerCase(),
          passwordHash: 'x',
          roles: ['AUTHOR'],
        },
      });
      authorId = authorUser.id;
      if (row['author']) this.ids.set(row['author'], authorId);
    }

    const parentId = row['post'] && row['post'] !== '' ? this.ids.get(row['post']) : undefined;

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? `Media ${row['id']}`,
        slug: row['slug'] ?? `media-${row['id'] ?? Date.now()}`,
        status: (statusMap[row['status'] ?? 'inherit'] ?? 'INHERIT') as any,
        type: 'ATTACHMENT' as any,
        mimeType: row['mime_type'] ?? null,
        parentId: parentId ?? null,
        excerpt: row['caption'] ?? null,
        content: row['description'] ?? null,
        publishedAt: row['date'] ? new Date(row['date']) : new Date(),
        createdAt: row['date'] ? new Date(row['date']) : new Date(),
        updatedAt: row['modified'] ? new Date(row['modified']) : undefined,
      },
    });

    if (row['alt_text']) {
      await this.prisma.postMeta.create({
        data: { postId: post.id, metaKey: '_wp_attachment_image_alt', metaValue: row['alt_text'] },
      });
    }

    if (row['id']) {
      this.ids.set(row['id'], post.id);
    }
  }
});
