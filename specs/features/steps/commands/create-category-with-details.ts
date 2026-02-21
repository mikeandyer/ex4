import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 已認證用戶建立分類（DataTable 完整欄位）
When('用戶 {string} 建立分類：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  const row = table.hashes()[0];

  const body: Record<string, unknown> = {};
  if (row['name'] !== undefined) body.name = row['name'];
  if (row['description'] !== undefined) body.description = row['description'];
  if (row['slug'] !== undefined) body.slug = row['slug'];
  if (row['parent'] !== undefined) {
    body.parent = row['parent'] === '0' ? 0 : (this.ids.get(row['parent']) ?? row['parent']);
  }
  if (row['meta'] !== undefined) body.meta = JSON.parse(row['meta']);

  const response = await fetch(`${this.baseUrl}/api/categories`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    if (data.id) {
      this.ids.set(data.name, data.id);
    }
  }
});
