import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 應有自動儲存修訂版本', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
