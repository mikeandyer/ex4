import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目的 id 應已設定', async function (this: CustomWorld, ) {
    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    if (!record.id) throw new Error('Expected id to be set');
});
