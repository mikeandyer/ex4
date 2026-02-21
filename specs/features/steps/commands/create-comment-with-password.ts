import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立留言，文章為 {string}，內容為 {string}，密碼為 {string}', async function (this: CustomWorld, userName: string, postAlias: string, content: string, password: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const postDbId = this.ids.get(postAlias) ?? postAlias;

  const response = await fetch(`${this.baseUrl}/api/comments`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ post: postDbId, content, password }),
  });

  this.lastResponse = response;
});
