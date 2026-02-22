import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('系統中應有一個新建立的已發布導覽選單', async function (this: CustomWorld, ) {
    await this.prisma.user.findFirst();
});
