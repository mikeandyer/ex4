import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢導航列表，篩選狀態為 {string}', async function (this: CustomWorld, status: string) {
  const url = new URL(`${this.baseUrl}/api/navigations`);
  url.searchParams.set('status', status);

  this.lastResponse = await fetch(url.toString());
});
