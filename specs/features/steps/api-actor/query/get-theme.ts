import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢佈景主題 {string}', async function (this: CustomWorld, userName: string, stylesheet: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const effectiveStylesheet = stylesheet === '' ? '__empty__' : stylesheet;
  const response = await fetch(`${this.baseUrl}/api/themes/${effectiveStylesheet}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
