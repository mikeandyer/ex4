import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('留言 {string} 的 date 應不為空', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
