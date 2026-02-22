import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新模板組件 {string}，標題為 {string}', async function (this: CustomWorld, partId: string, title: string) {
  const realId = this.ids.get(partId) ?? partId;
  const response = await fetch(`${this.baseUrl}/api/template-parts/${realId}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title }),
  });
  this.lastResponse = response;
});
