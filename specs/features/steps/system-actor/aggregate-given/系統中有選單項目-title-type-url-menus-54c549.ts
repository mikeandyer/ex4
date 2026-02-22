import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有選單項目 {string}，title {string}，type {string}，url {string}，menus {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string, param5: string) {
  const STATUS_MAP = { draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE', pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH' };
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = 'PUBLISH';
  const menuIds = param4 ? [(this.ids.get(param4) ?? param4)] : [];
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param2 ?? 'Item', slug: (param2 ?? 'item').toLowerCase().replace(/\\s+/g, '-'), status },
    create: { id: explicitId, authorId, title: param2 ?? 'Item', slug: (param2 ?? 'item').toLowerCase().replace(/\\s+/g, '-'), status, type: 'NAV_MENU_ITEM', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  const menuId = this.ids.get(param5) ?? param5;
  if (menuId) await this.prisma.termRelationship.upsert({ where: { postId_termId: { postId: post.id, termId: menuId } }, update: {}, create: { postId: post.id, termId: menuId, sortOrder: 0 } });
  await this.prisma.postMeta.upsert({ where: { postId_metaKey: { postId: post.id, metaKey: '_menu_item_url' } }, update: { metaValue: param3 ?? '' }, create: { postId: post.id, metaKey: '_menu_item_url', metaValue: param3 ?? '' } });
  this.ids.set(param1, post.id);

});
