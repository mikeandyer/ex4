import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下外掛：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    const pluginId = row['plugin'];
    if (!pluginId) throw new Error('外掛資料列缺少 plugin 欄位');

    await this.prisma.plugin.upsert({
      where: { id: pluginId },
      update: {
        name: row['name'] ?? pluginId,
        status: row['status'] ?? 'inactive',
        version: row['version'] ?? null,
        author: row['author'] ?? null,
        description: row['description'] ?? null,
        requiresWp: row['requires_wp'] ?? null,
        requiresPhp: row['requires_php'] ?? null,
        networkOnly: row['network_only'] === 'true',
      },
      create: {
        id: pluginId,
        name: row['name'] ?? pluginId,
        status: row['status'] ?? 'inactive',
        version: row['version'] ?? null,
        author: row['author'] ?? null,
        description: row['description'] ?? null,
        pluginUri: null,
        authorUri: null,
        textdomain: null,
        requiresWp: row['requires_wp'] ?? null,
        requiresPhp: row['requires_php'] ?? null,
        networkOnly: row['network_only'] === 'true',
      },
    });
  }
});
