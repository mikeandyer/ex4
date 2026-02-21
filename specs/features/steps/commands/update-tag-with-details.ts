import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新標籤 {string}：', async function (this: CustomWorld, userName: string, tagId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token`);
  const realId = this.ids.get(tagId) ?? tagId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['name']) body['name'] = row['name'];
  if (row['slug']) body['slug'] = row['slug'];
  if (row['description']) body['description'] = row['description'];
  const response = await fetch(`${this.baseUrl}/api/tags/${realId}`, {
    method: 'POST',
    headers: { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
});
