import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新網站設定：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const row = table.hashes()[0];
  const body: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(row)) {
    if (value === 'true') body[key] = true;
    else if (value === 'false') body[key] = false;
    else if (/^-?\d+$/.test(value)) body[key] = Number(value);
    else body[key] = value;
  }

  const response = await fetch(`${this.baseUrl}/api/settings`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
});
