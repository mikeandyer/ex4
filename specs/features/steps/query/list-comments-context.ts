import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 用戶 {string} 查詢留言列表，context 為 {string}
 * @handler Query-Handler
 * @description 已認證用戶查詢留言列表並指定 context（edit context 需 Editor+）
 */
When('用戶 {string} 查詢留言列表，context 為 {string}', async function (this: CustomWorld, userName: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
