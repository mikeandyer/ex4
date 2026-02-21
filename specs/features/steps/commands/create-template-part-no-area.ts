import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立模板組件，slug 為 {string} 但未提供 area', async function (this: CustomWorld, userName: string, slug: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const response = await fetch(`${this.baseUrl}/api/template-parts`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ slug }),
  });
  this.lastResponse = response;
});
