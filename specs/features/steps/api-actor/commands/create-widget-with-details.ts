import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 建立小工具：', async function (this: CustomWorld, actorName: string, table: DataTable) {
  const token = this.memo.get(`${actorName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${actorName}' 的 token，請先認證`);

  const row = table.hashes()[0] ?? {};
  const { id_base, sidebar, ...instanceFields } = row;
  const instance = Object.keys(instanceFields).length > 0 ? { raw: instanceFields } : undefined;

  const response = await fetch(`${this.baseUrl}/api/widgets`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
    body: JSON.stringify({ id_base, sidebar, instance }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
  if (response.ok) {
    const data = this.queryResult as Record<string, unknown>;
    if (data.id) this.ids.set(data.id as string, data.id as string);
  }
});
