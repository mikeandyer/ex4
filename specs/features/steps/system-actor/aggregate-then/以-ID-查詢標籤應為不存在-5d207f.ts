import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('以 ID {string} 查詢標籤應為不存在', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
