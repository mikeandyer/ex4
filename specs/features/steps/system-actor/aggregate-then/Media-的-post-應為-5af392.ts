import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('Media {string} 的 post 應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    await this.prisma.user.findFirst();
});
