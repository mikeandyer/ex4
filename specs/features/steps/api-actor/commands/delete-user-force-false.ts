import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 刪除用戶 {string}，force 為 false，reassign 為 {string}', async function (this: CustomWorld, actorName: string, userId: string, reassignId: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const id = this.ids.get(userId) ?? userId;
  const reassign = this.ids.get(reassignId) ?? reassignId;

  const response = await fetch(`${this.baseUrl}/api/users/${id}?force=false&reassign=${reassign}`, {
    method: 'DELETE',
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
