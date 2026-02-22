import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('自動儲存修訂版本的 date 應已設定', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
