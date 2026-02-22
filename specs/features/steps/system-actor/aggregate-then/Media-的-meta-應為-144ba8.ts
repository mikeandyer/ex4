import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('Media {string} 的 meta {string} 應為 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    await this.prisma.user.findFirst();
});
