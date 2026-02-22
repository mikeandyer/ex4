import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立標籤，名稱為 {string}，meta 為 \\{{string}: {string}}', async function (this: CustomWorld, userName: string, name: string, metaKey: string, metaValue: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const response = await fetch(`${this.baseUrl}/api/tags`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ name, meta: { [metaKey]: metaValue } }),
  });
  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    this.ids.set(name, data.id);
    this.queryResult = data;
  }
});
