import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下已註冊側邊欄：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
