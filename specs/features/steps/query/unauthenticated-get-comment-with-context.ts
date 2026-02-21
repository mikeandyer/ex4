import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言 {string}，context 為 {string}
 * @handler Query-Handler
 * @description 未認證用戶查詢單一留言並指定 context
 */
When('未認證用戶查詢留言 {string}，context 為 {string}', async function (this: CustomWorld, commentAlias: string, context: string) {
  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;
  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}?${params}`);
  this.lastResponse = response;
});
