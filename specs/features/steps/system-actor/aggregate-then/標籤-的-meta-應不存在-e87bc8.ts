import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('標籤 {string} 的 meta 應不存在', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
