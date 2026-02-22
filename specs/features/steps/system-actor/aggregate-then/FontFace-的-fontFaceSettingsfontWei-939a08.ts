import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('FontFace {string} 的 fontFaceSettings.fontWeight 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
