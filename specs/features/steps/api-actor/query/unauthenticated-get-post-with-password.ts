import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章 {string}，密碼為 {string}', async function (this: CustomWorld, postId: string, password: string) {
  const dbId = this.ids.get(postId) ?? '00000000-0000-0000-0000-000000000000';

  const params = new URLSearchParams({ password });
  const response = await fetch(`${this.baseUrl}/api/posts/${dbId}?${params}`);

  this.lastResponse = response;
});
