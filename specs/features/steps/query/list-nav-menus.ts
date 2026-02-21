import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢導覽選單列表', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  this.lastResponse = await fetch(`${this.baseUrl}/api/nav-menus`, {
    headers: { Authorization: `Bearer ${token}` },
  });
});
