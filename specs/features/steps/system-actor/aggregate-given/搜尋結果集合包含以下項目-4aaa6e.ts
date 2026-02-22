import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('搜尋結果集合包含以下項目：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
