import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新自己的用戶資料，{word} 為 {string}', async function (this: CustomWorld, actorName: string, field: string, value: string) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/users/me`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ [field]: value }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
