import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊以下本地區塊模式：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
