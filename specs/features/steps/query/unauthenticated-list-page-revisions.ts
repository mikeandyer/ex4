import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面 {string} 的修訂版本列表', async function (this: CustomWorld, pageId: string) {
  const parentDbId = this.ids.get(pageId) ?? pageId;

  const response = await fetch(`${this.baseUrl}/api/pages/${parentDbId}/revisions`);

  this.lastResponse = response;
});
