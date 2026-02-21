import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢範本 {string} 的修訂版本列表，per_page 為 {int}', async function (this: CustomWorld, userName: string, templateId: string, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(templateId) ?? templateId;
  const params = new URLSearchParams({ per_page: String(perPage) });
  const response = await fetch(`${this.baseUrl}/api/templates/${encodeURIComponent(realId)}/revisions?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
