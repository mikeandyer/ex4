import { PrismaClient } from '@generated/prisma';

export interface SetPostAssociationsCommand {
  postId: string;
  categoryIds?: (string | number)[];
  tagIds?: (string | number)[];
  featuredMediaId?: string | number;
  meta?: Record<string, string>;
}

export class SetPostAssociationsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: SetPostAssociationsCommand): Promise<void> {
    const post = await this.prisma.post.findUnique({ where: { id: command.postId } });
    if (!post) {
      throw new Error('post not found');
    }

    if (command.categoryIds && command.categoryIds.length > 0) {
      for (const catId of command.categoryIds) {
        const term = await this.prisma.term.findFirst({
          where: { id: String(catId), taxonomy: 'CATEGORY' },
        });
        if (!term) {
          throw new Error('invalid category id');
        }
        await this.prisma.termRelationship.create({
          data: { postId: command.postId, termId: term.id },
        });
      }
    }

    if (command.tagIds && command.tagIds.length > 0) {
      for (const tagId of command.tagIds) {
        const term = await this.prisma.term.findFirst({
          where: { id: String(tagId), taxonomy: 'TAG' },
        });
        if (!term) {
          throw new Error('invalid tag id');
        }
        await this.prisma.termRelationship.create({
          data: { postId: command.postId, termId: term.id },
        });
      }
    }

    if (command.featuredMediaId) {
      const attachment = await this.prisma.post.findFirst({
        where: { id: String(command.featuredMediaId), type: 'ATTACHMENT' },
      });
      if (!attachment) {
        throw new Error('invalid attachment id');
      }
      await this.prisma.post.update({
        where: { id: command.postId },
        data: { featuredMediaId: attachment.id },
      });
    }

    if (command.meta) {
      for (const [key, value] of Object.entries(command.meta)) {
        await this.prisma.postMeta.create({
          data: { postId: command.postId, metaKey: key, metaValue: value },
        });
      }
    }
  }
}
