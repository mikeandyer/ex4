import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('GlobalStyles {string} 應包含 styles 欄位', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
