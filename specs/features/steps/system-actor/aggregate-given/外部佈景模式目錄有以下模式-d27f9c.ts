import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('外部佈景模式目錄有以下模式：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();

});
