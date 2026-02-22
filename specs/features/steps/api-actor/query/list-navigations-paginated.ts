import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢導航列表，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, page: number, perPage: number) {
  const url = new URL(`${this.baseUrl}/api/navigations`);
  url.searchParams.set('page', String(page));
  url.searchParams.set('per_page', String(perPage));

  this.lastResponse = await fetch(url.toString());
});
