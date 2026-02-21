import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，搜尋 {string}
 * @handler Query-Handler
 * @description 未認證用戶依關鍵字搜尋留言
 */
When('未認證用戶查詢留言列表，搜尋 {string}', async function (this: CustomWorld, keyword: string) {
  const params = new URLSearchParams({ search: keyword });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
