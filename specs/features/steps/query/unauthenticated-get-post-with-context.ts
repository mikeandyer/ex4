import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章 {string}，context 為 {string}', async function (this: CustomWorld, postId: string, context: string) {
  const dbId = this.ids.get(postId) ?? '00000000-0000-0000-0000-000000000000';

  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/posts/${dbId}?${params}`);

  this.lastResponse = response;
});
