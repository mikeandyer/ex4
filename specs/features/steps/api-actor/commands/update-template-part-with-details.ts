import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新模板組件 {string}：', async function (this: CustomWorld, userName: string, partId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(partId) ?? partId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['title']) body['title'] = row['title'];
  if (row['content']) body['content'] = row['content'];
  if (row['description']) body['description'] = row['description'];
  if (row['status']) body['status'] = row['status'];
  if (row['area']) body['area'] = row['area'];
  const response = await fetch(`${this.baseUrl}/api/template-parts/${realId}`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
});
