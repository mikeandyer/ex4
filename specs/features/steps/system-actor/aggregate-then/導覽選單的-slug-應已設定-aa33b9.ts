import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('導覽選單的 slug 應已設定', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
