import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下標籤：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    const term = await this.prisma.term.create({
      data: {
        name: row['name'],
        slug: row['slug'] ?? row['name'].toLowerCase().replace(/\s+/g, '-'),
        taxonomy: 'TAG',
        description: row['description'] ?? null,
        count: row['count'] ? parseInt(row['count'], 10) : 0,
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], term.id);
    }
  }
});
