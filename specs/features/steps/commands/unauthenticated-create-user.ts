import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立用戶，username 為 {string}，email 為 {string}，password 為 {string}', async function (this: CustomWorld, username: string, email: string, password: string) {
  const response = await fetch(`${this.baseUrl}/api/users`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username, email, password }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
