import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('外部區塊目錄中無符合 {string} 的區塊外掛', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
