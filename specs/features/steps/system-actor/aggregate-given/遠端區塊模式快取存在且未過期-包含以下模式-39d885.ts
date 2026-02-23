import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('遠端區塊模式快取存在且未過期，包含以下模式：', async function (this: CustomWorld, table: DataTable) {
  await this.prisma.user.findFirst();
  // Store table for aggregate setup (patterns to mock)
  this.memo.set('blockPatternsTable', table);
});
