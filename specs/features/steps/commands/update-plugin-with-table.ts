import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新外掛 {string}：', async function (this: CustomWorld, userName: string, pluginId: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  if (row['status'] !== undefined) body.status = row['status'];

  const response = await fetch(`${this.baseUrl}/api/plugins/${encodeURIComponent(pluginId)}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });

  this.lastResponse = response;
});
