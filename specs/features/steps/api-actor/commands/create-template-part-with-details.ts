import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立模板組件：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const row = table.hashes()[0];
  const body: Record<string, unknown> = { slug: row['slug'], area: row['area'] };
  if (row['title']) body['title'] = row['title'];
  if (row['status']) body['status'] = row['status'];
  if (row['content']) body['content'] = row['content'];
  if (row['description']) body['description'] = row['description'];
  const response = await fetch(`${this.baseUrl}/api/template-parts`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
  if (response.ok) {
    const data = await response.clone().json();
    this.ids.set(row['slug'], data.id);
    if (row['id']) this.ids.set(row['id'], data.id);
  }
});
