import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立用戶：', async function (this: CustomWorld, actorName: string, table: DataTable) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const row = table.hashes()[0] ?? {};

  const response = await fetch(`${this.baseUrl}/api/users`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify(row),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
  if (response.ok) {
    const data = this.queryResult as Record<string, unknown>;
    if (data.id && row['username']) this.ids.set(row['username'] as string, data.id as string);
  }
});
