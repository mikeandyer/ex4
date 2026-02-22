import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

Given(
  /^系統中有文章 ID 集合 (\[.+\])$/,
  async function (this: CustomWorld, jsonArray: string) {
    const refs = JSON.parse(jsonArray) as string[];
    const firstUserId = (await this.prisma.user.findFirst())?.id;
    if (!firstUserId) throw new Error('No user exists');

    for (let i = 0; i < refs.length; i++) {
      const ref = refs[i];
      const explicitId = postRefToUuid(ref);

      const post = await this.prisma.post.upsert({
        where: { id: explicitId },
        update: {},
        create: {
          id: explicitId,
          authorId: firstUserId,
          title: `Post ${i + 1}`,
          slug: `post-${ref}-${i}`,
          type: 'POST',
          format: 'STANDARD',
          commentStatus: 'OPEN',
          pingStatus: 'OPEN',
        },
      });

      this.ids.set(ref, post.id);
    }
  },
);
