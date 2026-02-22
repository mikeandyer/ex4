import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('以 itemId {string} 查詢應回傳 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
