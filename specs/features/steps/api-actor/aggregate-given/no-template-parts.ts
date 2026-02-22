import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中無模板組件', async function (this: CustomWorld) {
  await this.prisma.post.deleteMany({
    where: { type: 'WP_TEMPLATE_PART' as any },
  });
});
