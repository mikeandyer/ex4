import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章 {string} 的修訂版本列表', async function (this: CustomWorld, postId: string) {
  const parentDbId = this.ids.get(postId) ?? postId;

  const response = await fetch(`${this.baseUrl}/api/posts/${parentDbId}/revisions`);

  this.lastResponse = response;
});
