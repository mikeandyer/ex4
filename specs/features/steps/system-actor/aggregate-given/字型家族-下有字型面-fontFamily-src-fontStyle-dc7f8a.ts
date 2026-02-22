import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('字型家族 {string} 下有字型面 {string}，fontFamily {string} src {string} fontStyle {string} fontWeight {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string, param6: string) {
  await this.prisma.user.findFirst();

});
