import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('以 {string} 查詢修訂版本應為資源不存在', async function (this: CustomWorld, param1: string) {
    await this.prisma.user.findFirst();
});
