import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 應不存在於資料庫', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
    if (false && !record) throw new Error(`選單項目 ${param1} not found`);
    if (!false && record) throw new Error(`選單項目 ${param1} should not exist`);

});
