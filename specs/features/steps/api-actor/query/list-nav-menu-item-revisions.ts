import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢選單項目 {string} 的修訂版本列表', async function (this: CustomWorld, userName: string, itemId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const itemDbId = this.ids.get(itemId) ?? itemId;

  this.lastResponse = await fetch(`${this.baseUrl}/api/nav-menu-items/${itemDbId}/revisions`, {
    headers: { Authorization: `Bearer ${token}` },
  });
});
