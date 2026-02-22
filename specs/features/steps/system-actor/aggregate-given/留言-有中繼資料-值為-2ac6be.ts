import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('留言 {string} 有中繼資料 {string} 值為 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  await this.prisma.user.findFirst();

});
