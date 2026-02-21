import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢導覽選單列表', async function (this: CustomWorld) {
  this.lastResponse = await fetch(`${this.baseUrl}/api/nav-menus`);
});
