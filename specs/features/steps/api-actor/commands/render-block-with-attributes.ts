import { When, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 渲染區塊 {string}，attributes 為：', async function (this: CustomWorld, userName: string, blockName: string, table: DataTable) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const row = table.hashes()[0];
  const attributes: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(row)) {
    if (value === 'true') attributes[key] = true;
    else if (value === 'false') attributes[key] = false;
    else if (/^\d+$/.test(value)) attributes[key] = Number(value);
    else attributes[key] = value;
  }

  const response = await fetch(`${this.baseUrl}/api/block-renderer/${encodeURIComponent(blockName)}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ attributes }),
  });

  this.lastResponse = response;
});
