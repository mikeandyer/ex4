import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新文章 {string}，標題為 {string}', async function (this: CustomWorld, userName: string, postId: string, title: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(postId) ?? '00000000-0000-0000-0000-000000000000';

  const response = await fetch(`${this.baseUrl}/api/posts/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
