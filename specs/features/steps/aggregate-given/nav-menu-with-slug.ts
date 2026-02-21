import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有導覽選單，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  const term = await this.prisma.term.create({
    data: {
      name: slug,
      slug,
      taxonomy: 'NAV_MENU',
    },
  });

  this.ids.set(slug, term.id);
});
