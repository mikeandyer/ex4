import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 查詢範本列表，wp_id 為 {int}', async function (this: CustomWorld, userName: string, wpId: number) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const params = new URLSearchParams({ wp_id: String(wpId) });
  const response = await fetch(`${this.baseUrl}/api/templates?${params}`, {
    headers: { 'Authorization': `Bearer ${token}` },
  });
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
