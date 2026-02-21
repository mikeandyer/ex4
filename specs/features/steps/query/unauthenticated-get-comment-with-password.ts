import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言 {string}，密碼為 {string}
 * @handler Query-Handler
 * @description 未認證用戶查詢密碼保護文章的留言（帶 password 參數）
 */
When('未認證用戶查詢留言 {string}，密碼為 {string}', async function (this: CustomWorld, commentAlias: string, password: string) {
  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;
  const params = new URLSearchParams({ password });

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}?${params}`);
  this.lastResponse = response;
});
