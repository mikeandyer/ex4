import { PrismaClient } from '@generated/prisma';

const STATUS_MAP: Record<string, string> = {
  approve: 'APPROVE',
  hold: 'HOLD',
  spam: 'SPAM',
  trash: 'TRASH',
};

const VALID_STATUSES = new Set(['approve', 'hold', 'spam', 'trash']);

function isValidEmail(s: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(s);
}

function isValidUrl(s: string): boolean {
  try {
    new URL(s);
    return true;
  } catch {
    return false;
  }
}

export interface ApplyCommentPartialUpdateCommand {
  comment_id: string;
  content?: string;
  status?: string;
  author_name?: string;
  author_email?: string;
  author_url?: string;
  date?: string;
  meta?: Record<string, string>;
}

export class ApplyCommentPartialUpdateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyCommentPartialUpdateCommand): Promise<void> {
    const commentId = command.comment_id;
    const comment = await this.prisma.comment.findUnique({ where: { id: commentId } });
    if (!comment) {
      throw new Error('comment not found');
    }

    const hasAny =
      command.content !== undefined ||
      command.status !== undefined ||
      command.author_name !== undefined ||
      command.author_email !== undefined ||
      command.author_url !== undefined ||
      command.date !== undefined ||
      (command.meta && Object.keys(command.meta).length > 0);
    if (!hasAny) {
      throw new Error('at least one updatable field is required');
    }

    if (command.author_email !== undefined && !isValidEmail(command.author_email)) {
      throw new Error('invalid email format');
    }
    if (command.author_url !== undefined && !isValidUrl(command.author_url)) {
      throw new Error('invalid URL format');
    }
    if (command.status !== undefined && !VALID_STATUSES.has(command.status.toLowerCase())) {
      throw new Error('invalid status');
    }

    const updateData: Record<string, unknown> = {};
    if (command.content !== undefined) updateData.content = command.content;
    if (command.status !== undefined) {
      updateData.status = STATUS_MAP[command.status.toLowerCase()] ?? command.status;
    }
    if (command.author_name !== undefined) updateData.authorName = command.author_name;
    if (command.author_email !== undefined) updateData.authorEmail = command.author_email;
    if (command.author_url !== undefined) updateData.authorUrl = command.author_url;
    if (command.date !== undefined) {
      const d = new Date(command.date);
      updateData.createdAt = d;
      updateData.createdAtGmt = d;
    }

    if (Object.keys(updateData).length > 0) {
      await this.prisma.comment.update({
        where: { id: commentId },
        data: updateData as any,
      });
    }

    if (command.meta && Object.keys(command.meta).length > 0) {
      for (const [k, v] of Object.entries(command.meta)) {
        await this.prisma.commentMeta.upsert({
          where: { commentId_metaKey: { commentId, metaKey: k } },
          update: { metaValue: v },
          create: {
            id: crypto.randomUUID(),
            commentId,
            metaKey: k,
            metaValue: v,
          },
        });
      }
    }
  }
}
