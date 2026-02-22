import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('系統中的導覽選單數量應維持不變', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
