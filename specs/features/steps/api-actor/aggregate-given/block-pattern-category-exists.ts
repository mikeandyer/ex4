import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下區塊模式分類：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    await this.prisma.blockPatternCategory.upsert({
      where: { name: row['name'] },
      update: {},
      create: {
        name: row['name'],
        label: row['label'] ?? row['name'],
        description: row['description'] ?? '',
      },
    });
  }
});
