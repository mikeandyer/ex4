import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 取得全域樣式 {string}', async function (this: CustomWorld, userName: string, gsId: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(gsId) ?? gsId;

  const response = await fetch(`${this.baseUrl}/api/global-styles/${dbId}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
