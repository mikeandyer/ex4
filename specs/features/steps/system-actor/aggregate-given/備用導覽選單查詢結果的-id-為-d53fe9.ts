import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('備用導覽選單查詢結果的 id 為 {string}', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();

});
