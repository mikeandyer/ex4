import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下小工具類型：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    const id = row['id'];

    await this.prisma.widgetType.upsert({
      where: { id },
      update: {
        name: row['name'] ?? id,
        description: row['description'] ?? '',
        classname: row['classname'] ?? null,
        isMulti: row['is_multi'] === 'false' ? false : true,
      },
      create: {
        id,
        name: row['name'] ?? id,
        description: row['description'] ?? '',
        classname: row['classname'] ?? null,
        isMulti: row['is_multi'] === 'false' ? false : true,
      },
    });

    this.ids.set(id, id);
  }
});
