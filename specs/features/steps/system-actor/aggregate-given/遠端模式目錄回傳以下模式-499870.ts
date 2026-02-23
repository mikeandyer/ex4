import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端模式目錄回傳以下模式：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();
  this.memo.set('remotePatternsTable', table);
});
