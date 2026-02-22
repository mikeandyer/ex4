import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立區塊：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['title']) body.title = row['title'];
  if (row['content']) body.content = row['content'];
  if (row['status']) body.status = row['status'];
  if (row['slug']) body.slug = row['slug'];
  if (row['password']) body.password = row['password'];
  if (row['date']) body.date = row['date'];

  const response = await fetch(`${this.baseUrl}/api/blocks`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
