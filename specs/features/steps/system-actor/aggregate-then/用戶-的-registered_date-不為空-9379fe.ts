import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 registered_date 不為空', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1);
    const user = id ? await this.prisma.user.findUnique({ where: { id } }) : await this.prisma.user.findFirst({ where: { username: param1 } });
    if (!user) throw new Error(`User ${param1} not found`);
    if (!user.registeredAt) throw new Error('Expected registered_date to be non-empty');
});
