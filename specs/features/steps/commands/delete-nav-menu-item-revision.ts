import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除選單項目 {string} 的修訂版本 {string}，force 為 false', async function (this: CustomWorld, userName: string, itemId: string, revisionId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedItemId = this.ids.get(itemId) ?? itemId;
  const resolvedRevisionId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedItemId}/revisions/${resolvedRevisionId}`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});

When('用戶 {string} 刪除選單項目 {string} 的修訂版本 {string}', async function (this: CustomWorld, userName: string, itemId: string, revisionId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedItemId = this.ids.get(itemId) ?? itemId;
  const resolvedRevisionId = this.ids.get(revisionId) ?? revisionId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedItemId}/revisions/${resolvedRevisionId}`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${token}`,
    },
  });

  this.lastResponse = response;
});
