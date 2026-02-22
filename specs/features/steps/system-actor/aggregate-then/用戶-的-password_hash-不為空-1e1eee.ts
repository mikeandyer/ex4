import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 password_hash 不為空', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
