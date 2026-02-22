import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目的 menus 應僅有 {int} 個', async function (this: CustomWorld, param1: number) {
    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const rels = await this.prisma.termRelationship.findMany({ where: { postId: record.id } });
    if (rels.length !== param1) {
      throw new Error(`Expected menus to have ${param1} items, got ${rels.length}`);
    }
});
