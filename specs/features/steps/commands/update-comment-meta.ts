import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新留言 {string}，meta 為 {string}', async function (this: CustomWorld, userName: string, commentAlias: string, metaJson: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;
  const meta = JSON.parse(metaJson);

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ meta }),
  });

  this.lastResponse = response;
});
