import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢側邊欄 {string}', async function (this: CustomWorld, sidebarId: string) {
  const response = await fetch(`${this.baseUrl}/api/sidebars/${encodeURIComponent(sidebarId)}`);
  this.lastResponse = response;
});
