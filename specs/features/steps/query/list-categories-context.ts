import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 已認證用戶查詢分類列表（context）
When('用戶 {string} 查詢分類列表，context 為 {string}', async function (this: CustomWorld, userName: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  this.lastResponse = response;
});
