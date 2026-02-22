import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有字型家族 {string}，name {string}，slug {string}，fontFamily {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const slug = (param3 ?? param2 ?? param1).toLowerCase().replace(/\\s+/g, '-');
  const font = await this.prisma.fontFamily.upsert({
    where: { slug },
    update: { name: param2 ?? param1, fontFamily: param4 ?? 'sans-serif' },
    create: { name: param2 ?? param1, slug, fontFamily: param4 ?? 'sans-serif' },
  });
  this.ids.set(param1, font.id);

});
