import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新網站設定：', async function (this: CustomWorld, table: DataTable) {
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
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  this.lastResponse = response;
});
