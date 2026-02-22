import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中依序註冊以下區塊模式分類：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
