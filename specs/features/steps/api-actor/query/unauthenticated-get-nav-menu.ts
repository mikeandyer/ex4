import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢導覽選單 {string}', async function (this: CustomWorld, menuId: string) {
  const menuDbId = this.ids.get(menuId) ?? menuId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/nav-menus/${menuDbId}`);
});
