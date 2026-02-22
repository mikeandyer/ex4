import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('先前已查詢並快取了 category {string} 的結果', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
