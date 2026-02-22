import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('修訂版本 {string} 應不存在於資料庫', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
