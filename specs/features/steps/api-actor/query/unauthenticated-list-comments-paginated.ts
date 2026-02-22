import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，page 為 {int}，per_page 為 {int}
 * @handler Query-Handler
 * @description 未認證用戶查詢留言列表並指定分頁參數
 */
When('未認證用戶查詢留言列表，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, page: number, perPage: number) {
  const params = new URLSearchParams({
    page: String(page),
    per_page: String(perPage),
  });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
