import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除用戶 {string}，force 為 true，reassign 為 {string}', async function (this: CustomWorld, userId: string, reassignId: string) {
  const id = this.ids.get(userId) ?? userId;
  const reassign = this.ids.get(reassignId) ?? reassignId;

  const response = await fetch(`${this.baseUrl}/api/users/${id}?force=true&reassign=${reassign}`, {
    method: 'DELETE',
    headers: { 'Content-Type': 'application/json' },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
