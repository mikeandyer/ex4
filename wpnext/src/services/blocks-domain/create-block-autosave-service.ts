import { PrismaClient } from '@generated/prisma';

export interface CreateBlockAutosaveCommand {
  blockId?: string;
  parentBlockId?: string;
  requesterId?: string;
  title?: string;
  content?: string;
  excerpt?: string;
}

export interface CreateBlockAutosaveResult {
  id: string;
  parentId: string;
  title: string;
  content: string | null;
  author: string;
}

export class CreateBlockAutosaveService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: CreateBlockAutosaveCommand): Promise<CreateBlockAutosaveResult> {
    const blockId = (command.blockId ?? command.parentBlockId) as string;
    const requesterId = command.requesterId as string;
    if (!blockId) throw new Error('block not found');
    if (!requesterId) throw new Error('requester required');

    if (command.excerpt != null) {
      throw new Error('excerpt is not supported for block autosave');
    }

    const block = await this.prisma.post.findFirst({
      where: { id: blockId, type: 'WP_BLOCK' },
    });
    if (!block) throw new Error('block not found');

    const hasContent =
      (command.title != null && String(command.title).trim() !== '') ||
      (command.content != null);
    if (!hasContent) throw new Error('at least one of title, content is required');

    const title = command.title != null ? String(command.title) : block.title;
    const content = command.content != null ? String(command.content) : block.content;
    const now = new Date();

    const isDraft = block.status === 'DRAFT';
    const isAuthor = block.authorId === requesterId;

    if (isDraft && isAuthor) {
      await this.prisma.post.update({
        where: { id: blockId },
        data: { title, content, updatedAt: now, updatedAtGmt: now },
      });
      return {
        id: blockId,
        parentId: blockId,
        title,
        content,
        author: requesterId,
      };
    }

    const existingAutosave = await this.prisma.post.findFirst({
      where: {
        parentId: blockId,
        authorId: requesterId,
        type: 'REVISION',
      },
    });

    if (existingAutosave) {
      const sameContent =
        existingAutosave.title === title &&
        (existingAutosave.content ?? '') === (content ?? '');
      if (sameContent) {
        return {
          id: existingAutosave.id,
          parentId: existingAutosave.parentId!,
          title: existingAutosave.title,
          content: existingAutosave.content,
          author: existingAutosave.authorId,
        };
      }
      const updated = await this.prisma.post.update({
        where: { id: existingAutosave.id },
        data: {
          title,
          content,
          updatedAt: now,
          updatedAtGmt: now,
        },
      });
      return {
        id: updated.id,
        parentId: updated.parentId!,
        title: updated.title,
        content: updated.content,
        author: updated.authorId,
      };
    }

    const revision = await this.prisma.post.create({
      data: {
        authorId: requesterId,
        parentId: blockId,
        title,
        slug: block.slug,
        content,
        status: 'INHERIT',
        type: 'REVISION',
        publishedAt: now,
        publishedAtGmt: now,
        createdAt: now,
        createdAtGmt: now,
      },
    });

    return {
      id: revision.id,
      parentId: revision.parentId!,
      title: revision.title,
      content: revision.content,
      author: revision.authorId,
    };
  }
}
