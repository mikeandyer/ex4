import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除留言 {string}', async function (this: CustomWorld, commentAlias: string) {
  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}`, {
    method: 'DELETE',
    headers: { 'Content-Type': 'application/json' },
  });

  this.lastResponse = response;
});
