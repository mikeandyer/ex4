import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，排序為 {string} 順序為 {string}
 * @handler Query-Handler
 * @description 未認證用戶查詢留言列表並指定排序方式
 */
When('未認證用戶查詢留言列表，排序為 {string} 順序為 {string}', async function (this: CustomWorld, orderby: string, order: string) {
  const params = new URLSearchParams({ orderby, order });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
