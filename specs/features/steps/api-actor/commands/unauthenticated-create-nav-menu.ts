import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立導覽選單，名稱為 {string}', async function (this: CustomWorld, name: string) {
  const response = await fetch(`${this.baseUrl}/api/nav-menus`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ name }),
  });

  this.lastResponse = response;
});
