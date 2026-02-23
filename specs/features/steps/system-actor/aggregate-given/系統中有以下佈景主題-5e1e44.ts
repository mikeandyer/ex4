import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下佈景主題：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    const stylesheet = row['stylesheet'];
    if (!stylesheet) continue;
    await this.prisma.theme.upsert({
      where: { id: stylesheet },
      update: {
        name: row['name'] ?? stylesheet,
        template: row['template'] ?? stylesheet,
        status: row['status'] === 'active' ? 'active' : 'inactive',
      },
      create: {
        id: stylesheet,
        name: row['name'] ?? stylesheet,
        stylesheet,
        template: row['template'] ?? stylesheet,
        status: row['status'] === 'active' ? 'active' : 'inactive',
        isBlockTheme: true,
      },
    });
    this.ids.set(stylesheet, stylesheet);
  }
});
