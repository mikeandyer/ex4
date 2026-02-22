import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 未認證用戶刪除分類（預期 401）
When('未認證用戶刪除分類 {string}', async function (this: CustomWorld, catId: string) {
  const id = this.ids.get(catId) ?? catId;
  const response = await fetch(`${this.baseUrl}/api/categories/${id}`, {
    method: 'DELETE',
  });
  this.lastResponse = response;
});
