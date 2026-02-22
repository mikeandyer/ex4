import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶透過 \/me 端點更新用戶資料，(\w+) 為 "([^"]*)"$/, async function (this: CustomWorld, field: string, value: string) {
  const response = await fetch(`${this.baseUrl}/api/users/me`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ [field]: value }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
