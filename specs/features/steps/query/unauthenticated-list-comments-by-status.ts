import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 未認證用戶查詢留言列表，篩選狀態為 {string}
 * @handler Query-Handler
 * @description 未認證用戶嘗試依狀態篩選留言列表（應被拒絕，需認證）
 */
When('未認證用戶查詢留言列表，篩選狀態為 {string}', async function (this: CustomWorld, status: string) {
  const params = new URLSearchParams({ status });

  const response = await fetch(`${this.baseUrl}/api/comments?${params}`);
  this.lastResponse = response;
});
