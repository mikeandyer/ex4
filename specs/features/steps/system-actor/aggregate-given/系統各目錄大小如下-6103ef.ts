import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統各目錄大小如下：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();
  this.memo.set('directorySizesTable', table);
});
