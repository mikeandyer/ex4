import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 已認證用戶查詢單一分類（帶 context）
When('用戶 {string} 查詢分類 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, catId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const realId = this.ids.get(catId) ?? catId;
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/categories/${realId}?${params}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  this.lastResponse = response;
});
