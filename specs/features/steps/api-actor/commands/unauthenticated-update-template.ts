import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新範本 {string}，title 為 {string}', async function (this: CustomWorld, templateId: string, title: string) {
  const realId = this.ids.get(templateId) ?? templateId;
  const response = await fetch(`${this.baseUrl}/api/templates/${realId}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title }),
  });
  this.lastResponse = response;
});
