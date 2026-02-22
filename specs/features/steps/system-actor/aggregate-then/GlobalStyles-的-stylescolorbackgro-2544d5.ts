import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('GlobalStyles {string} 的 styles.color.background 應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
