import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('模板組件 {string} 無修訂版本', async function (this: CustomWorld, param1: string) {
  const parentId = this.ids.get(param1) ?? param1;
  await this.prisma.post.deleteMany({
    where: { parentId, type: 'REVISION' },
  });
});
