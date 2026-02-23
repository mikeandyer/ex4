import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, STATUS_MAP } from '../helpers/post-given-helper';

Given('系統中有頁面 {string}，status {string}，title {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const explicitId = postRefToUuid(param1);
  const authorId = (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const status = (STATUS_MAP[(param2 ?? 'draft').toLowerCase()] ?? 'DRAFT') as any;
  const title = param3 ?? 'Page';
  const slug = title.toLowerCase().replace(/\s+/g, '-');
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title, slug, status },
    create: { id: explicitId, authorId, title, slug, status, type: 'PAGE', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN' },
  });
  this.ids.set(param1, post.id);
});
