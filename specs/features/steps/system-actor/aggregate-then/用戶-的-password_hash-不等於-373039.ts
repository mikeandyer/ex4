import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 password_hash 不等於 {string}', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1);
    const user = id ? await this.prisma.user.findUnique({ where: { id } }) : await this.prisma.user.findFirst({ where: { username: param1 } });
    if (!user) throw new Error(`User ${param1} not found`);
    if (user.passwordHash === param2) throw new Error(`Expected password_hash not to equal ${param2}`);
});
