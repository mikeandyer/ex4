import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統的網站設定為：', async function (this: CustomWorld, table: DataTable) {
  const row = table.hashes()[0];

  for (const [key, value] of Object.entries(row)) {
    await this.prisma.option.upsert({
      where: { optionName: key },
      update: { optionValue: value },
      create: { optionName: key, optionValue: value, autoload: true },
    });
  }
});
