import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除標籤 {string}', async function (this: CustomWorld, tagId: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const response = await fetch(`${this.baseUrl}/api/tags/${realId}`, {
    method: 'DELETE',
  });
  this.lastResponse = response;
});
