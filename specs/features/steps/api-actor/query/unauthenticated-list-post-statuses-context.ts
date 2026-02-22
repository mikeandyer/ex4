import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章狀態列表，context 為 {string}', async function (this: CustomWorld, context: string) {
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/post-statuses?${params}`);
  this.lastResponse = response;
});
