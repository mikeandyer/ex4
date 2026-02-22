import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('外部區塊目錄中有以下區塊外掛：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
