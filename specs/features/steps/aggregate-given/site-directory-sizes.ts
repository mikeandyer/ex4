import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統的目錄大小為：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    await this.prisma.siteDirectorySize.upsert({
      where: { directory: row['directory'] },
      update: {
        size: BigInt(row['size'] ?? 0),
        debug: row['debug'] ?? '',
      },
      create: {
        directory: row['directory'],
        size: BigInt(row['size'] ?? 0),
        debug: row['debug'] ?? '',
      },
    });
  }
});
