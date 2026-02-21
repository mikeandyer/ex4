import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 永久刪除留言 {string}', async function (this: CustomWorld, userName: string, commentAlias: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}?force=true`, {
    method: 'DELETE',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});
