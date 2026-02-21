import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢模板組件 {string} 的修訂版本列表，context 為 {string}', async function (this: CustomWorld, userName: string, partId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(partId) ?? partId;
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/template-parts/${encodeURIComponent(realId)}/revisions?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
