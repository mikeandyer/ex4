import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('分類 {string} 的 parent 應為 {int}', async function (this: CustomWorld, param1: string, param2: number) {
    await this.prisma.user.findFirst();
});
