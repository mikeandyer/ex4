import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得全域樣式 {string}，context 為 {string}', async function (this: CustomWorld, userName: string, gsId: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(gsId) ?? gsId;
  const params = new URLSearchParams({ context });

  const response = await fetch(`${this.baseUrl}/api/global-styles/${dbId}?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
