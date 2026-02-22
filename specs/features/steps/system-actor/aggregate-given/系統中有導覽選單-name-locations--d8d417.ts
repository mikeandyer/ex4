import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有導覽選單 {string}，name {string}，locations [{string}]', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const name = param2 ?? param1;
  const slug = (param2 ?? param1).toLowerCase().replace(/\s+/g, '-');
  const explicitId = termRefToUuid(param1, 7);
  let term = await this.prisma.term.findFirst({ where: { slug, taxonomy: 'NAV_MENU' } });
  if (term) {
    await this.prisma.term.update({ where: { id: term.id }, data: { name } });
  } else {
    term = await this.prisma.term.create({ data: { id: explicitId, name, slug, taxonomy: 'NAV_MENU' } });
  }
  this.ids.set(param1, term.id);

});
