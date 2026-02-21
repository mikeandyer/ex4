import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢用戶 {string}', async function (this: CustomWorld, actorName: string, userId: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const id = userId === 'me' ? 'me' : (this.ids.get(userId) ?? userId);

  const response = await fetch(`${this.baseUrl}/api/users/${id}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
