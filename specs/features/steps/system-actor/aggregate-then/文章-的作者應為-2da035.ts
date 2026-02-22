import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的作者應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
