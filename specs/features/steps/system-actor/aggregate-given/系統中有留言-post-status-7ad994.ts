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
  '系統中有留言 {string}，post {string}，status {string}',
  async function (this: CustomWorld, commentIdRef: string, postRef: string, statusStr: string) {
    const postId = this.ids.get(postRef) ?? postRef;
    const status = (COMMENT_STATUS_MAP[statusStr.toLowerCase()] ?? 'HOLD') as 'APPROVE' | 'HOLD' | 'SPAM' | 'TRASH';
    const explicitId = commentRefToUuid(commentIdRef);

    const comment = await this.prisma.comment.upsert({
      where: { id: explicitId },
      update: { postId, status },
      create: {
        id: explicitId,
        postId,
        status,
        content: 'Comment content',
      },
    });
    this.ids.set(commentIdRef, comment.id);
  },
);
