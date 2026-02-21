import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新文章 {string}，author 為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string, postId: string, authorName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(postId) ?? '00000000-0000-0000-0000-000000000000';

  let authorId = this.ids.get(authorName);
  if (!authorId) {
    const user = await this.prisma.user.upsert({
      where: { username: authorName },
      update: {},
      create: {
        username: authorName,
        email: `${authorName.toLowerCase()}@test.com`,
        slug: authorName.toLowerCase(),
        displayName: authorName,
        passwordHash: 'hashed_password_placeholder',
        roles: ['AUTHOR'],
      },
    });
    authorId = user.id;
    this.ids.set(authorName, user.id);
  }

  const response = await fetch(`${this.baseUrl}/api/posts/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ author: authorId }),
  });

  this.lastResponse = response;
});
