import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 區塊目錄中有以下區塊：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    await this.prisma.blockDirectoryItem.create({
      data: {
        id: row['id'] ?? row['name'].replace('/', '-'),
        name: row['name'],
        title: row['title'] ?? '',
        description: row['description'] ?? '',
        rating: row['rating'] ? Number(row['rating']) : 0,
        ratingCount: row['rating_count'] ? Number(row['rating_count']) : 0,
        activeInstalls: row['active_installs'] ? Number(row['active_installs']) : 0,
        author: row['author'] ?? '',
        icon: row['icon'] ?? null,
        lastUpdated: row['last_updated'] ? new Date(row['last_updated']) : null,
        humanizedUpdated: row['humanized_updated'] ?? null,
        authorBlockRating: row['author_block_rating'] ? Number(row['author_block_rating']) : 0,
        authorBlockCount: row['author_block_count'] ? Number(row['author_block_count']) : 0,
      },
    });
  }
});
