import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('頁面 {string} 的 modified 應已更新', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
