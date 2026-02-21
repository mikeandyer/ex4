import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢自己的應用程式密碼列表，context 為 {string}', async function (this: CustomWorld, userName: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/users/me/application-passwords?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
