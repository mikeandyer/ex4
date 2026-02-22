import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('目標網址 {string} 回應 HTML，title {string}，icon 缺失，description {string}，image 缺失', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  await this.prisma.user.findFirst();

});
