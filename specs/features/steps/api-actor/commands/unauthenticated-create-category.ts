import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 未認證用戶建立分類（預期 401）
When('未認證用戶建立分類，名稱為 {string}', async function (this: CustomWorld, name: string) {
  const response = await fetch(`${this.baseUrl}/api/categories`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name }),
  });
  this.lastResponse = response;
});
