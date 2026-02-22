import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Command-Handler — 已認證用戶更新分類（DataTable 多欄位）
When('用戶 {string} 更新分類 {string}：', async function (this: CustomWorld, userName: string, catId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);
  const id = this.ids.get(catId) ?? catId;

  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};

  if (row.name !== undefined) body.name = row.name;
  if (row.description !== undefined) body.description = row.description;
  if (row.slug !== undefined) body.slug = row.slug;
  if (row.parent !== undefined) {
    const parentVal = row.parent;
    if (parentVal === '0' || parentVal === 0) {
      body.parent = 0;
    } else {
      body.parent = this.ids.get(String(parentVal)) ?? parentVal;
    }
  }

  const response = await fetch(`${this.baseUrl}/api/categories/${id}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
});
