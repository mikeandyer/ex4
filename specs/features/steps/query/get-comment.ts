import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 查詢留言 {string}
 * @handler Query-Handler
 * @description 已認證用戶透過 ID 查詢單一留言（GET /api/comments/:id）
 */
When('用戶 {string} 查詢留言 {string}', async function (this: CustomWorld, userName: string, commentAlias: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
