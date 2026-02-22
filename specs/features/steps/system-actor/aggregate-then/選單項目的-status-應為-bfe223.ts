import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目的 status 應為 {string}', async function (this: CustomWorld, param1: string) {
    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const meta = await this.prisma.postMeta.findFirst({ where: { postId: record.id, metaKey: '_menu_item_' + 'status' } });
    const actual = meta?.metaValue ?? (record as Record<string, unknown>)['status'];
    if (String(actual) !== String(param1)) {
      throw new Error(`Expected status to be ${param1}, got ${actual}`);
    }
});
