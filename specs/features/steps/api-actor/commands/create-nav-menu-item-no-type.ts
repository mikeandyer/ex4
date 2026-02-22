import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立選單項目，title 為 {string}，url 為 {string}，menus 為 {string}', async function (this: CustomWorld, userName: string, title: string, url: string, menuId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedMenuId = this.ids.get(menuId) ?? menuId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ title, url, menus: resolvedMenuId }),
  });

  this.lastResponse = response;
});
