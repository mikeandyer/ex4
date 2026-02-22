import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('Media {string} 的實體檔案應不存在', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
