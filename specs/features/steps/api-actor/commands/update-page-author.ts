import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新頁面 {string}，author 為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string, pageId: string, authorName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';

  let authorId = this.ids.get(authorName);
  if (!authorId) {
    const user = await this.prisma.user.findFirst({ where: { username: authorName } });
    if (!user) {
      const newUser = await this.prisma.user.create({
        data: {
          username: authorName,
          email: `${authorName.toLowerCase()}@test.com`,
          slug: authorName.toLowerCase(),
          displayName: authorName,
          passwordHash: 'hashed_password_placeholder',
          roles: ['AUTHOR'],
        },
      });
      authorId = newUser.id;
      this.ids.set(authorName, newUser.id);
    } else {
      authorId = user.id;
      this.ids.set(authorName, user.id);
    }
  }

  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ author: authorId }),
  });

  this.lastResponse = response;
});
