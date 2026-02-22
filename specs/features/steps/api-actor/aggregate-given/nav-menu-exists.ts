import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下導覽選單：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    if (row['name'] !== undefined) {
      // NAV_MENU Term
      const term = await this.prisma.term.create({
        data: {
          name: row['name'],
          slug: row['slug'] ?? row['name'].toLowerCase().replace(/\s+/g, '-'),
          taxonomy: 'NAV_MENU',
          description: row['description'] ?? null,
        },
      });

      if (row['id']) {
        this.ids.set(row['id'], term.id);
      }
      this.ids.set(row['name'], term.id);

      if (row['auto_add'] !== undefined) {
        await this.prisma.termMeta.upsert({
          where: { termId_metaKey: { termId: term.id, metaKey: 'auto_add' } },
          update: { metaValue: row['auto_add'] },
          create: { termId: term.id, metaKey: 'auto_add', metaValue: row['auto_add'] },
        });
      }
    } else if (row['title'] !== undefined) {
      // WP_NAVIGATION Post
      const statusMap: Record<string, string> = {
        'PUBLISH': 'PUBLISH', 'DRAFT': 'DRAFT', 'PRIVATE': 'PRIVATE',
        'TRASH': 'TRASH', 'AUTO_DRAFT': 'AUTO_DRAFT',
      };
      const status = statusMap[row['status']] ?? (row['status'] ? row['status'].toUpperCase() : 'DRAFT');

      let authorId = this.ids.get('system_author');
      if (!authorId) {
        const user = await this.prisma.user.upsert({
          where: { username: 'system_author' },
          update: {},
          create: {
            username: 'system_author',
            email: 'system_author@test.com',
            slug: 'system-author',
            displayName: 'System Author',
            passwordHash: 'hashed_password_placeholder',
            roles: ['ADMINISTRATOR'],
          },
        });
        authorId = user.id;
        this.ids.set('system_author', user.id);
      }

      const post = await this.prisma.post.create({
        data: {
          authorId,
          title: row['title'],
          slug: row['slug'] ?? row['title'].toLowerCase().replace(/\s+/g, '-'),
          content: row['content'] ?? null,
          status: status as any,
          type: 'WP_NAVIGATION',
          publishedAt: row['date'] ? new Date(row['date']) : (status === 'PUBLISH' ? new Date() : null),
          createdAt: row['date'] ? new Date(row['date']) : new Date(),
        },
      });

      if (row['id']) {
        this.ids.set(row['id'], post.id);
      }
      this.ids.set(row['title'], post.id);
    }
  }
});
