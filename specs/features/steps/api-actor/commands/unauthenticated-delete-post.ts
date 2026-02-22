import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除文章 {string}', async function (this: CustomWorld, postId: string) {
  const dbId = this.ids.get(postId) ?? '00000000-0000-0000-0000-000000000000';

  const response = await fetch(`${this.baseUrl}/api/posts/${dbId}`, {
    method: 'DELETE',
    headers: {
      'Content-Type': 'application/json',
    },
  });

  this.lastResponse = response;
});
