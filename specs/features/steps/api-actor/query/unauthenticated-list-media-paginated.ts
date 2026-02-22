import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢媒體列表，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, page: number, perPage: number) {
  const params = new URLSearchParams({ page: String(page), per_page: String(perPage) });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
    this.memo.set('total', response.headers.get('X-WP-Total') ?? '0');
    this.memo.set('totalPages', response.headers.get('X-WP-TotalPages') ?? '1');
  }
});
