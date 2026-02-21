import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除模板組件 {string}', async function (this: CustomWorld, partId: string) {
  const realId = this.ids.get(partId) ?? partId;
  const response = await fetch(`${this.baseUrl}/api/template-parts/${realId}`, {
    method: 'DELETE',
  });
  this.lastResponse = response;
});
