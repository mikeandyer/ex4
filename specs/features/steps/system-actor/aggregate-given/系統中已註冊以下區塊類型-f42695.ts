import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊以下區塊類型：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    const name = row['name'];
    if (!name) continue;
    const parentVal = row['parent'];
    const parentJson = parentVal && parentVal.trim() !== '' ? JSON.stringify([parentVal]) : null;
    await this.prisma.blockType.upsert({
      where: { name },
      update: {
        title: row['title'] ?? name,
        description: row['description'] ?? '',
        category: row['category'] ?? null,
        isDynamic: row['is_dynamic'] === 'true',
        apiVersion: row['api_version'] ? parseInt(row['api_version'], 10) : 2,
        parent: parentJson,
      },
      create: {
        name,
        title: row['title'] ?? name,
        description: row['description'] ?? '',
        category: row['category'] ?? null,
        isDynamic: row['is_dynamic'] === 'true',
        apiVersion: row['api_version'] ? parseInt(row['api_version'], 10) : 2,
        parent: parentJson,
      },
    });
    this.ids.set(name, name);
  }
});
