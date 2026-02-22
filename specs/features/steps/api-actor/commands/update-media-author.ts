import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新媒體 {string}，author 為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string, mediaId: string, authorName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(mediaId) ?? mediaId;
  let authorDbId = this.ids.get(authorName);
  if (!authorDbId) {
    // Auto-create the target user if not already in context
    const user = await this.prisma.user.upsert({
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
    authorDbId = user.id;
    this.ids.set(authorName, authorDbId);
  }

  const response = await fetch(`${this.baseUrl}/api/media/${dbId}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ author: authorDbId }),
  });

  this.lastResponse = response;
  try {
    this.queryResult = await response.clone().json();
  } catch {
    // ignore parse failures for non-JSON responses
  }
});
