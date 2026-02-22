import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導航修訂版本的 content 應為 {string}', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
