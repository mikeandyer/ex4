import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，per_page 為 {int}
 * @handler Query-Handler
 * @description 未認證用戶查詢留言列表並僅指定 per_page 參數（用於測試最大值限制）
 */
When('未認證用戶查詢留言列表，per_page 為 {int}', async function (this: CustomWorld, perPage: number) {
  const params = new URLSearchParams({ per_page: String(perPage) });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
