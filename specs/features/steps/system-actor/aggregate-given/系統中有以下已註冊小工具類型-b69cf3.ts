import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下已註冊小工具類型：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
