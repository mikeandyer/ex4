import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下佈景主題：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    const stylesheet = row['stylesheet'];
    const theme = await this.prisma.theme.create({
      data: {
        id: stylesheet,
        name: row['name'] ?? stylesheet,
        stylesheet: stylesheet,
        template: row['template'] ?? stylesheet,
        status: row['status'] === 'active' ? 'active' : 'inactive',
        isBlockTheme: row['is_block_theme'] === 'true',
        version: row['version'] ?? null,
        requiresWp: row['requires_wp'] ?? null,
        requiresPhp: row['requires_php'] ?? null,
        screenshot: row['screenshot'] ?? null,
        description: row['description'] ?? null,
        author: row['author'] ?? null,
      },
    });
    this.ids.set(stylesheet, theme.id);
  }
});
