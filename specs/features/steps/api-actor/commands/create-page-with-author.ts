import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立頁面，標題為 {string}，author 為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string, title: string, authorName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  let authorId = this.ids.get(authorName);
  if (!authorId) {
    const user = await this.prisma.user.findFirst({ where: { username: authorName } });
    if (!user) throw new Error(`找不到用戶 '${authorName}' 的 ID`);
    authorId = user.id;
    this.ids.set(authorName, user.id);
  }

  const response = await fetch(`${this.baseUrl}/api/pages`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title, author: authorId }),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(title, data.id);
  }
});
