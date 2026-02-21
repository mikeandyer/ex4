import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下分類：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    // Resolve parent ID if provided and non-zero
    let parentId: string | null = null;
    if (row['parent'] && row['parent'] !== '0') {
      parentId = this.ids.get(row['parent']) ?? row['parent'];
    }

    const term = await this.prisma.term.create({
      data: {
        name: row['name'],
        slug: row['slug'] ?? row['name'].toLowerCase().replace(/\s+/g, '-'),
        taxonomy: 'CATEGORY',
        description: row['description'] ?? null,
        count: row['count'] ? Number(row['count']) : 0,
        parentId,
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], term.id);
    }
  }
});
