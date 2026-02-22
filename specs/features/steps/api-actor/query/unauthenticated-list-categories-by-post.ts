import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（依文章篩選）
When('未認證用戶查詢分類列表，post 為 {string}', async function (this: CustomWorld, postId: string) {
  const resolvedId = this.ids.get(postId) ?? postId;
  const params = new URLSearchParams({ post: resolvedId });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
