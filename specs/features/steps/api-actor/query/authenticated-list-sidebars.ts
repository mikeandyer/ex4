import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢側邊欄列表', async function (this: CustomWorld, userName: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/sidebars`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});

When('用戶 {string} 查詢側邊欄列表，context 為 {string}', async function (this: CustomWorld, userName: string, context: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const response = await fetch(`${this.baseUrl}/api/sidebars?context=${encodeURIComponent(context)}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
});
