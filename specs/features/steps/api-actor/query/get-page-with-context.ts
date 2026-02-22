import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面 {string}，context 為 {string}', async function (this: CustomWorld, pageId: string, context: string) {
  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';
  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});

When('用戶 {string} 查詢頁面 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, pageId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(pageId) ?? '00000000-0000-0000-0000-000000000000';
  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/pages/${dbId}?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});
