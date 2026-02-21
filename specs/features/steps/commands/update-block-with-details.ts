import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新區塊 {string}：', async function (this: CustomWorld, userName: string, blockId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(blockId) ?? blockId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['title'] !== undefined) body.title = row['title'];
  if (row['content'] !== undefined) body.content = row['content'];
  if (row['status'] !== undefined) body.status = row['status'];
  if (row['slug'] !== undefined) body.slug = row['slug'];
  if ('password' in row) body.password = row['password'];
  if (row['date'] !== undefined) body.date = row['date'];

  const response = await fetch(`${this.baseUrl}/api/blocks/${dbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
