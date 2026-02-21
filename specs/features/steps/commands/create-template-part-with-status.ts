import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立模板組件，slug 為 {string}，area 為 {string}，狀態為 {string}', async function (this: CustomWorld, userName: string, slug: string, area: string, status: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const response = await fetch(`${this.baseUrl}/api/template-parts`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ slug, area, status }),
  });
  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    this.ids.set(slug, data.id);
  }
});
