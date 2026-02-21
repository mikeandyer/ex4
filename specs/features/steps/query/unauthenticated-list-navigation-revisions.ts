import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢導航 {string} 的修訂版本列表', async function (this: CustomWorld, navId: string) {
  const navDbId = this.ids.get(navId) ?? navId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/navigations/${navDbId}/revisions`);
});
