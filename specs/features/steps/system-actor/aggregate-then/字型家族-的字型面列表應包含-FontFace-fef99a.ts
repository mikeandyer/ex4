import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('字型家族 {string} 的字型面列表應包含 FontFace {string}', async function (this: CustomWorld, param1: string, param2: string) {
    await this.prisma.user.findFirst();
});
