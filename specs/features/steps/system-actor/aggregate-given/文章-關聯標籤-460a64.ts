import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('文章 {string} 關聯標籤 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  await this.prisma.user.findFirst();

});
