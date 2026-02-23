import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統 ZIP 生成功能發生內部錯誤', async function (this: CustomWorld) {
  await this.prisma.option.upsert({
    where: { optionName: '_test_simulate_export_error' },
    update: { optionValue: 'true' },
    create: { optionName: '_test_simulate_export_error', optionValue: 'true', autoload: false },
  });
});
