import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立小工具，id_base 為 {string}，sidebar 為 {string}', async function (this: CustomWorld, idBase: string, sidebar: string) {
  const response = await fetch(`${this.baseUrl}/api/widgets`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ id_base: idBase, sidebar }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
