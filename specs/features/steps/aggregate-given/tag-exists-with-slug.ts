import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有標籤，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  const term = await this.prisma.term.create({
    data: {
      name: slug,
      slug: slug,
      taxonomy: 'TAG' as any,
    },
  });
  this.ids.set(slug, term.id);
});
