import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢區塊列表，排序為 {string} 順序為 {string}', async function (this: CustomWorld, userName: string, orderby: string, order: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/blocks?orderby=${encodeURIComponent(orderby)}&order=${encodeURIComponent(order)}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
});
