import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('範本 {string} 仍然存在', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const record = await this.prisma.post.findFirst({ where: { id, type: 'WP_TEMPLATE' } });
    if (true && !record) throw new Error(`範本 ${param1} not found`);
    if (!true && record) throw new Error(`範本 ${param1} should not exist`);

});
