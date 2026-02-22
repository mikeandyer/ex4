import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { commentRefToUuid } from '../helpers/post-given-helper';

const COMMENT_STATUS_MAP: Record<string, string> = {
  approve: 'APPROVE',
  hold: 'HOLD',
  spam: 'SPAM',
  trash: 'TRASH',
};

Given(
  '系統中有留言 {string}，post {string}，status {string}，content {string}，author {string}',
  async function (
    this: CustomWorld,
    commentIdRef: string,
    postRef: string,
    statusStr: string,
    content: string,
    authorRef: string,
  ) {
    const postId = this.ids.get(postRef) ?? postRef;
    const authorId = this.ids.get(authorRef) ?? authorRef;
    const status = (COMMENT_STATUS_MAP[statusStr.toLowerCase()] ?? 'HOLD') as 'APPROVE' | 'HOLD' | 'SPAM' | 'TRASH';
    const user = authorId ? await this.prisma.user.findUnique({ where: { id: authorId } }) : null;
    const explicitId = commentRefToUuid(commentIdRef);

    const comment = await this.prisma.comment.upsert({
      where: { id: explicitId },
      update: { postId, status, content, authorId: authorId || null, authorName: user?.displayName ?? authorRef },
      create: {
        id: explicitId,
        postId,
        status,
        content,
        authorId: authorId || null,
        authorName: user?.displayName ?? authorRef,
        authorEmail: user?.email ?? `${authorRef}@test.com`,
      },
    });
    this.ids.set(commentIdRef, comment.id);
  },
);
