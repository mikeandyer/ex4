import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('外部佈景模式目錄有 {int} 筆模式', async function (this: CustomWorld, param1: number) {
  await this.prisma.user.findFirst();

});
