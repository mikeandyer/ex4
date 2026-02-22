import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目的 classes 應包含 {string}', async function (this: CustomWorld, param1: string) {
    const record = await this.prisma.post.findFirst({ where: { type: 'NAV_MENU_ITEM' } });
    if (!record) throw new Error('No menu item found');
    const val = (record as Record<string, unknown>)['classes'];
    const meta = field === 'classes' || field === 'xfn' ? await this.prisma.postMeta.findFirst({ where: { postId: record.id, metaKey: '_menu_item_classes' } }) : null;
    const actualVal = meta?.metaValue ?? val;
    const arr = Array.isArray(actualVal) ? actualVal : (typeof actualVal === 'string' ? (actualVal as string).split(/\s+/) : []);
    if (!arr.some((x: unknown) => String(x) === param1)) {
      throw new Error(`Expected classes to contain ${param1}`);
    }
});
