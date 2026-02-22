import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢分類法 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, taxonomySlug: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/taxonomies/${taxonomySlug}?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
