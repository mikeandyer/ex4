import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊以下字型集合：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
