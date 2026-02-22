import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下網站設定：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
