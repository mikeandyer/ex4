import { When } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新導航 {string}：', async function (this: CustomWorld, userName: string, navId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedId = this.ids.get(navId) ?? navId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['title'] !== undefined) body.title = row['title'];
  if (row['content'] !== undefined) body.content = row['content'];
  if (row['slug'] !== undefined) body.slug = row['slug'];
  if (row['status'] !== undefined) body.status = row['status'];

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
