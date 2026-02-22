import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有選單項目 {string}，title {string}，type {string}，parent {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const STATUS_MAP = { draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE', pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH' };
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = 'PUBLISH';
  const menuIds = [];
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { parentId: this.ids.get(param3) ?? param3, title: param2 ?? 'Item', slug: (param2 ?? 'item').toLowerCase().replace(/\\s+/g, '-'), status },
    create: { id: explicitId, authorId, title: param2 ?? 'Item', slug: (param2 ?? 'item').toLowerCase().replace(/\\s+/g, '-'), status, type: 'NAV_MENU_ITEM', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param1, post.id);

});
