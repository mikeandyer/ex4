import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢頁面 {string} 的修訂版本列表，context 為 {string}', async function (this: CustomWorld, userName: string, pageId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const parentDbId = this.ids.get(pageId) ?? pageId;

  const response = await fetch(`${this.baseUrl}/api/pages/${parentDbId}/revisions?context=${encodeURIComponent(context)}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
