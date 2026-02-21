import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢標籤列表，post 為 {string}', async function (this: CustomWorld, postId: string) {
  const resolvedId = this.ids.get(postId) ?? postId;
  const params = new URLSearchParams({ post: resolvedId });
  const response = await fetch(`${this.baseUrl}/api/tags?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
