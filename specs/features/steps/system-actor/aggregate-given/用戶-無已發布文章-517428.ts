import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 無已發布文章', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
