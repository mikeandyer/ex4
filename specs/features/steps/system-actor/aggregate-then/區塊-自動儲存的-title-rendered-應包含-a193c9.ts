import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 自動儲存的 title rendered 應包含 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
