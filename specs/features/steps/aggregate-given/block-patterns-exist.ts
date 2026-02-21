import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下區塊模式：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    await this.prisma.blockPattern.create({
      data: {
        name: row['name'],
        title: row['title'] ?? '',
        description: row['description'] ?? '',
        content: row['content'] ?? `<!-- wp:paragraph --><p>${row['title'] ?? 'Block content'}</p><!-- /wp:paragraph -->`,
        categories: row['categories'] ? row['categories'].split(',').map((c: string) => c.trim()) : [],
        keywords: row['keywords'] ? row['keywords'].split(',').map((k: string) => k.trim()) : [],
        blockTypes: row['blockTypes'] ? row['blockTypes'].split(',').map((b: string) => b.trim()) : [],
        viewportWidth: row['viewportWidth'] ? Number(row['viewportWidth']) : null,
        inserter: row['inserter'] !== undefined ? row['inserter'] === 'true' : true,
        source: row['source'] ?? 'core',
      },
    });
  }
});
