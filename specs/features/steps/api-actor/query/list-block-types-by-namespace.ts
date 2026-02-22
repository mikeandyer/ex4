import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢區塊類型列表，namespace 為 {string}', async function (this: CustomWorld, userName: string, namespace: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const params = new URLSearchParams({ namespace });
  const response = await fetch(`${this.baseUrl}/api/block-types?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
