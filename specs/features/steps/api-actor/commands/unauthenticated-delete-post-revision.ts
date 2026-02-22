import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除文章 {string} 的修訂版本 {string}', async function (this: CustomWorld, postId: string, revisionId: string) {
  const parentDbId = this.ids.get(postId) ?? postId;
  const revDbId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/posts/${parentDbId}/revisions/${revDbId}`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
