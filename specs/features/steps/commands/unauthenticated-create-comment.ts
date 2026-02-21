import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立留言：', async function (this: CustomWorld, table: DataTable) {
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};

  if (row['post']) body.post = this.ids.get(row['post']) ?? row['post'];
  if (row['content']) body.content = row['content'];
  if (row['author_name']) body.author_name = row['author_name'];
  if (row['author_email']) body.author_email = row['author_email'];
  if (row['author_url']) body.author_url = row['author_url'];

  const response = await fetch(`${this.baseUrl}/api/comments`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
