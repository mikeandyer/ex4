import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有分類 {string}，name {string}，description {string}，parent {int}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: number) {
  const explicitId = termRefToUuid(param1, 5);
  const slug = (paramNames.includes('slug') ? param3 : param2 ?? param1).toLowerCase().replace(/\\s+/g, '-');
  const parentId = paramNames.includes('parent') ? (this.ids.get(param4 ?? param3) ?? null) : null;
  const term = await this.prisma.term.upsert({
    where: { slug_taxonomy: { slug, taxonomy: 'CATEGORY' } },
    update: { name: param2 ?? param1, parentId },
    create: { id: explicitId, name: param2 ?? param1, slug, taxonomy: 'CATEGORY', parentId },
  });
  this.ids.set(param1, term.id);

});
