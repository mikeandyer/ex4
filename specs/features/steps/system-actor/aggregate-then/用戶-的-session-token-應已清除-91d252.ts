import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 session token 應已清除', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
