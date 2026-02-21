import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢選單項目 {string} 的修訂版本列表', async function (this: CustomWorld, itemId: string) {
  const itemDbId = this.ids.get(itemId) ?? itemId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/nav-menu-items/${itemDbId}/revisions`);
});
