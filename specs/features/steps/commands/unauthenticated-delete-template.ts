import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除範本 {string}', async function (this: CustomWorld, templateId: string) {
  const realId = this.ids.get(templateId) ?? templateId;
  const response = await fetch(`${this.baseUrl}/api/templates/${realId}`, {
    method: 'DELETE',
  });
  this.lastResponse = response;
});
