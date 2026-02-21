import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢標籤 {string}', async function (this: CustomWorld, tagId: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const response = await fetch(`${this.baseUrl}/api/tags/${realId}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
