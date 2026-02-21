import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章狀態 {string}', async function (this: CustomWorld, slug: string) {
  const response = await fetch(`${this.baseUrl}/api/post-statuses/${encodeURIComponent(slug)}`);
  this.lastResponse = response;
});
