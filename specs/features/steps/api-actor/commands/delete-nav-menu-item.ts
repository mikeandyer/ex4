import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除選單項目 {string}，force 為 false', async function (this: CustomWorld, userName: string, itemId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(itemId) ?? itemId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedId}`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});

When('用戶 {string} 刪除選單項目 {string}', async function (this: CustomWorld, userName: string, itemId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(itemId) ?? itemId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedId}`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});
