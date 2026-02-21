import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新留言 {string}：', async function (this: CustomWorld, userName: string, commentAlias: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const commentDbId = this.ids.get(commentAlias) ?? commentAlias;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};

  if (row['content']) body.content = row['content'];
  if (row['status']) body.status = row['status'];
  if (row['author_name']) body.author_name = row['author_name'];
  if (row['author_email']) body.author_email = row['author_email'];
  if (row['author_url']) body.author_url = row['author_url'];
  if (row['date']) body.date = row['date'];

  const response = await fetch(`${this.baseUrl}/api/comments/${commentDbId}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
