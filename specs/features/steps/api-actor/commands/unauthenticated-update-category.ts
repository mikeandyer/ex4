import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 未認證用戶更新分類（預期 401）
When('未認證用戶更新分類 {string}，名稱為 {string}', async function (this: CustomWorld, catId: string, name: string) {
  const id = this.ids.get(catId) ?? catId;
  const response = await fetch(`${this.baseUrl}/api/categories/${id}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name }),
  });
  this.lastResponse = response;
});
