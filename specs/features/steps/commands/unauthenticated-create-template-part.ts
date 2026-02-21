import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立模板組件，slug 為 {string}，area 為 {string}', async function (this: CustomWorld, slug: string, area: string) {
  const response = await fetch(`${this.baseUrl}/api/template-parts`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ slug, area }),
  });
  this.lastResponse = response;
});
