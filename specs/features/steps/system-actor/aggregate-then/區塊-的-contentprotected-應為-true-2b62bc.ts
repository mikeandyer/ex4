import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 content.protected 應為 true', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_BLOCK' } });
    if (!record) throw new Error(`區塊 ${param1} not found`);
    const isProtected = !!(record.password && record.password.trim() !== '');
    if (!isProtected) {
      throw new Error(`Expected content.protected to be true, but password is empty`);
    }
});
