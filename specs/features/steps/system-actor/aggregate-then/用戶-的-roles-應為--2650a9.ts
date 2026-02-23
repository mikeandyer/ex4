import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 roles 應為 [{string}]', async function (this: CustomWorld, param1: string, param2: string) {
    const id = this.ids.get(param1);
    const user = id
      ? await this.prisma.user.findUnique({ where: { id } })
      : await this.prisma.user.findFirst({ where: { username: param1 } });
    if (!user) throw new Error(`User ${param1} not found`);
    const roles = (user.roles as string[]) ?? [];
    const expected = param2.toLowerCase();
    if (!roles.some((r: string) => r.toLowerCase() === expected)) {
      throw new Error(`Expected roles to contain ${param2}, got ${JSON.stringify(roles)}`);
    }
});
