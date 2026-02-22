import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢選單項目列表', async function (this: CustomWorld) {
  this.lastResponse = await fetch(`${this.baseUrl}/api/nav-menu-items`);
});
