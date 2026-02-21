import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新留言 {string}，內容為 {string}', async function (this: CustomWorld, commentAlias: string, content: string) {
  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ content }),
  });

  this.lastResponse = response;
});
