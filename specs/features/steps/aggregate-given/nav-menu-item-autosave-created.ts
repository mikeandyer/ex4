import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 已為選單項目 {string} 建立自動儲存，title 為 {string}', async function (this: CustomWorld, userName: string, itemId: string, title: string) {
  const parentDbId = this.ids.get(itemId);
  if (!parentDbId) throw new Error(`找不到選單項目 '${itemId}' 的 ID`);

  let authorId = this.ids.get(userName);
  if (!authorId) {
    const user = await this.prisma.user.upsert({
      where: { username: userName },
      update: {},
      create: {
        username: userName,
        email: `${userName.toLowerCase()}@test.com`,
        slug: userName.toLowerCase(),
        displayName: userName,
        passwordHash: 'hashed_password_placeholder',
        roles: ['ADMINISTRATOR'],
      },
    });
    authorId = user.id;
    this.ids.set(userName, user.id);
  }

  await this.prisma.post.create({
    data: {
      authorId,
      title,
      slug: `${parentDbId}-autosave-v1`,
      status: 'INHERIT',
      type: 'REVISION',
      parentId: parentDbId,
    },
  });
});
