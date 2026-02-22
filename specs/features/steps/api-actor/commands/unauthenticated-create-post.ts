import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立文章，標題為 {string}', async function (this: CustomWorld, title: string) {
  const response = await fetch(`${this.baseUrl}/api/posts`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
