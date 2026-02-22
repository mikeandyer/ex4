import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新用戶 {string}，{word} 為 {string}', async function (this: CustomWorld, userId: string, field: string, value: string) {
  const id = this.ids.get(userId) ?? userId;

  const response = await fetch(`${this.baseUrl}/api/users/${id}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ [field]: value }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
