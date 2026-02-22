import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('SiteSettings 的 description 應為 {string}', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
