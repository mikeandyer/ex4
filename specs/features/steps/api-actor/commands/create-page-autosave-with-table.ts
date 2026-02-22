import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 為頁面 {string} 建立自動儲存：', async function (this: CustomWorld, userName: string, pageId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const parentDbId = this.ids.get(pageId) ?? pageId;
  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['title'] !== undefined) body.title = row['title'];
  if (row['content'] !== undefined) body.content = row['content'];
  if (row['excerpt'] !== undefined) body.excerpt = row['excerpt'];

  const response = await fetch(`${this.baseUrl}/api/pages/${parentDbId}/autosaves`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
