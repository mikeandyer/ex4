import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下區塊模板：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
