import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新文章 {string}，標題為 {string}', async function (this: CustomWorld, postId: string, title: string) {
  const dbId = this.ids.get(postId) ?? '00000000-0000-0000-0000-000000000000';

  const response = await fetch(`${this.baseUrl}/api/posts/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
