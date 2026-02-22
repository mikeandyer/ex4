import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢選單項目列表，menus 為 {string}', async function (this: CustomWorld, userName: string, menuId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedMenuId = this.ids.get(menuId) ?? menuId;

  const url = new URL(`${this.baseUrl}/api/nav-menu-items`);
  url.searchParams.set('menus', resolvedMenuId);

  this.lastResponse = await fetch(url.toString(), {
    headers: { Authorization: `Bearer ${token}` },
  });
});
