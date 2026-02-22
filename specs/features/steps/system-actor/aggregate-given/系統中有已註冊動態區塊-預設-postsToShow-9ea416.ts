import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有已註冊動態區塊 {string}，預設 postsToShow {int}', async function (this: CustomWorld, param1: string, param2: number) {
  await this.prisma.user.findFirst();

});
