import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有標籤 {string}，name {string}，slug {string}，description {string}，count {int}，taxonomy {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string, param6: number) {
  const explicitId = termRefToUuid(param1, 6);
  const slug = (paramNames.includes('slug') ? param3 : param2 ?? param1).toLowerCase().replace(/\\s+/g, '-');
  const term = await this.prisma.term.upsert({
    where: { slug_taxonomy: { slug, taxonomy: 'TAG' } },
    update: { name: param2 ?? param1, description: paramNames.includes('description') ? param4 ?? null : null, count: paramNames.includes('count') ? parseInt(String(param5 ?? param4 ?? 0), 10) : 0 },
    create: { id: explicitId, name: param2 ?? param1, slug, taxonomy: 'TAG', description: paramNames.includes('description') ? param4 ?? null : null, count: paramNames.includes('count') ? parseInt(String(param5 ?? param4 ?? 0), 10) : 0 },
  });
  this.ids.set(param1, term.id);

});
