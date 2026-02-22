import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT',
  publish: 'PUBLISH',
  future: 'FUTURE',
  pending: 'PENDING',
  private: 'PRIVATE',
  trash: 'TRASH',
};

Given(
  '系統中有文章 {string}，status {string}，作者 {string}',
  async function (this: CustomWorld, postIdRef: string, status: string, authorName: string) {
    const authorId = this.ids.get(authorName) ?? authorName;
    const explicitId = postRefToUuid(postIdRef);
    const prismaStatus = STATUS_MAP[status.toLowerCase()] ?? 'DRAFT';

    const post = await this.prisma.post.upsert({
      where: { id: explicitId },
      update: { authorId, status: prismaStatus as any, title: 'Post', slug: `post-${postIdRef}` },
      create: {
        id: explicitId,
        authorId,
        title: 'Post',
        slug: `post-${postIdRef}`,
        status: prismaStatus as any,
        type: 'POST',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
      },
    });

    this.ids.set(postIdRef, post.id);
  },
);
