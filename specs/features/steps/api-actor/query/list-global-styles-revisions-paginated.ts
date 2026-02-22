import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢全域樣式 {string} 的修訂版本列表，page 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, gsId: string, page: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(gsId) ?? gsId;
  const params = new URLSearchParams({ page: String(page), per_page: String(perPage) });

  const response = await fetch(`${this.baseUrl}/api/global-styles/${dbId}/revisions?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
    this.memo.set('total', response.headers.get('X-WP-Total') ?? '0');
    this.memo.set('totalPages', response.headers.get('X-WP-TotalPages') ?? '1');
  }
});
