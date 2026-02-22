import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立選單項目，type 為 {string}，title 為 {string}，url 為 {string}，menus 為 {string}', async function (this: CustomWorld, userName: string, type: string, title: string, url: string, menuId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedMenuId = this.ids.get(menuId) ?? menuId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ type, menus: resolvedMenuId, url, title }),
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) this.ids.set(title, data.id);
  }
});
