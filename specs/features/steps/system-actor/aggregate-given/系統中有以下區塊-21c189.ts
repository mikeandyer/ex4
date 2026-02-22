import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下區塊：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
