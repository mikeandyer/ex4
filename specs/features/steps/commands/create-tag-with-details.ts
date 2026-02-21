import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立標籤：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const row = table.hashes()[0];
  const body: Record<string, unknown> = { name: row['name'] };
  if (row['slug']) body['slug'] = row['slug'];
  if (row['description']) body['description'] = row['description'];
  const response = await fetch(`${this.baseUrl}/api/tags`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    this.ids.set(row['name'], data.id);
    if (row['id']) this.ids.set(row['id'], data.id);
  }
});
