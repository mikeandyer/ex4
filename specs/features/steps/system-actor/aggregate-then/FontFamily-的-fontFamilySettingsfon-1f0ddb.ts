import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('FontFamily {string} 的 fontFamilySettings.fontFamily 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
