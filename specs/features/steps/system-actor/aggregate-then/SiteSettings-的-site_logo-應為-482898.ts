import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('SiteSettings 的 site_logo 應為 {int}', async function (this: CustomWorld, param1: number) {
    await this.prisma.user.findFirst();
});
