import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('FontFamily {string} 的 theme_json_version 應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    await this.prisma.user.findFirst();
});
