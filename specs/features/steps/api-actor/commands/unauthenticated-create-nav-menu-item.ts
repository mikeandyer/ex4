import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立選單項目，type 為 {string}，title 為 {string}，url 為 {string}，menus 為 {string}', async function (this: CustomWorld, type: string, title: string, url: string, menuId: string) {
  const resolvedMenuId = this.ids.get(menuId) ?? menuId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ type, title, url, menus: resolvedMenuId }),
  });

  this.lastResponse = response;
});
