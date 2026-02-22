import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有媒體 {string}，file {string}，作者 {string}，status {string}，title {string}，caption {string}，description {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string, param6: string, param7: string) {
  const explicitId = attachmentRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param4 ?? param3 ?? 'Media', slug: (param4 ?? param1).toLowerCase().replace(/\\s+/g, '-') },
    create: { id: explicitId, authorId, title: param4 ?? param3 ?? 'Media', slug: (param4 ?? param1).toLowerCase().replace(/\\s+/g, '-'), type: 'ATTACHMENT', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param1, post.id);

});
