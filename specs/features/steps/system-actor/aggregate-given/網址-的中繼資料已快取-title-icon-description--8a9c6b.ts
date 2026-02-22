import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('網址 {string} 的中繼資料已快取，title {string}，icon {string}，description {string}，image {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
  await this.prisma.user.findFirst();

});
