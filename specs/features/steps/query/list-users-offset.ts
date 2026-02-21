import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢用戶列表，offset 為 {int}，per_page 為 {int}', async function (this: CustomWorld, userName: string, offset: number, perPage: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/users?offset=${offset}&per_page=${perPage}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
