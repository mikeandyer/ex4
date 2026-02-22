import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('搜尋結果集合包含 {int} 筆項目：', async function (this: CustomWorld, param1: number) {
  await this.prisma.user.findFirst();

});
