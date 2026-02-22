import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('佈景主題已註冊以下選單位置：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
