import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下網站設定：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.rows();
  const header = rows[0];
  const keyIdx = header.indexOf('key');
  const valueIdx = header.indexOf('value');
  if (keyIdx < 0 || valueIdx < 0) throw new Error('DataTable must have key and value columns');

  for (let i = 1; i < rows.length; i++) {
    const row = rows[i];
    const key = String(row[keyIdx] ?? '').trim();
    const value = String(row[valueIdx] ?? '').trim();
    if (!key) continue;

    await this.prisma.option.upsert({
      where: { optionName: key },
      update: { optionValue: value },
      create: { optionName: key, optionValue: value },
    });
  }
});
