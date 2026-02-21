import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢標籤 {string}，context 為 {string}', async function (this: CustomWorld, tagId: string, context: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/tags/${realId}?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
