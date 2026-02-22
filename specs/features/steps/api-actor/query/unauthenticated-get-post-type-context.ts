import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章類型 {string}，context 為 {string}', async function (this: CustomWorld, slug: string, context: string) {
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/post-types/${encodeURIComponent(slug)}?${params}`);
  this.lastResponse = response;
});
