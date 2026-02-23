import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 meta {string} 應為 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
    const id = this.ids.get(param1);
    const user = id ? await this.prisma.user.findUnique({ where: { id } }) : await this.prisma.user.findFirst({ where: { username: param1 } });
    if (!user) throw new Error(`User ${param1} not found`);
    const meta = await this.prisma.userMeta.findUnique({
      where: { userId_metaKey: { userId: user.id, metaKey: param2 } },
    });
    const actual = meta?.metaValue ?? '';
    if (actual !== param3) throw new Error(`Expected meta "${param2}" to be "${param3}", got "${actual}"`);
});
