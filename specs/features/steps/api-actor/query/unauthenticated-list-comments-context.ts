import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，context 為 {string}
 * @handler Query-Handler
 * @description 未認證用戶查詢留言列表並指定 context（edit context 需認證）
 */
When('未認證用戶查詢留言列表，context 為 {string}', async function (this: CustomWorld, context: string) {
  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
