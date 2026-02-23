import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const ROLE_MAP: Record<string, string> = {
  administrator: 'ADMINISTRATOR',
  editor: 'EDITOR',
  author: 'AUTHOR',
  contributor: 'CONTRIBUTOR',
  subscriber: 'SUBSCRIBER',
};

Given('系統中有以下可見用戶集合：', async function (this: CustomWorld, table: DataTable) {
  const userIds: string[] = [];
  for (const row of table.hashes()) {
    const key = row['key'] ?? row['id'];
    const username = row['username'] ?? `user-${key}`;
    const slug = row['slug'] ?? username;
    const role = (row['role'] ?? row['roles'] ?? 'SUBSCRIBER').toUpperCase();
    const hasPublishedPosts = row['has_published_posts'] === 'true';
    const email = `${slug}@example.com`;
    const user = await this.prisma.user.upsert({
      where: { username },
      update: {
        displayName: row['name'] ?? username,
        slug,
        email,
        roles: [ROLE_MAP[role.toLowerCase()] ?? role],
      },
      create: {
        username,
        email,
        slug,
        displayName: row['name'] ?? username,
        passwordHash: 'hashed',
        roles: [ROLE_MAP[role.toLowerCase()] ?? role],
      },
    });
    if (key) this.ids.set(key, user.id);
    if (hasPublishedPosts) {
      await this.prisma.post.create({
        data: {
          authorId: user.id,
          title: 'Published',
          slug: `post-${user.id}`,
          status: 'PUBLISH',
          type: 'POST',
        },
      });
    }
    userIds.push(user.id);
  }
  this.memo.set('visibleUserIds', userIds);
});
