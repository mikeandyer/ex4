import { When } from '@cucumber/cucumber';
import { DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 為選單項目 {string} 建立自動儲存：', async function (this: CustomWorld, userName: string, itemId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const resolvedItemId = this.ids.get(itemId) ?? itemId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['title'] !== undefined) body.title = row['title'];
  if (row['url'] !== undefined) body.url = row['url'];
  if (row['status'] !== undefined) body.status = row['status'];

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedItemId}/autosaves`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
