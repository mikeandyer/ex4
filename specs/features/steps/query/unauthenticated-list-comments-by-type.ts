import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選類型為 {string}
 * @handler Query-Handler
 * @description 未認證用戶依留言類型篩選（comment, pingback, trackback）
 */
When('未認證用戶查詢留言列表，篩選類型為 {string}', async function (this: CustomWorld, type: string) {
  const params = new URLSearchParams({ type });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
