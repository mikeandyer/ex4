import { PrismaClient } from '@generated/prisma';

export interface CreatePageAutosaveCommand {
  pageId?: string;
  requesterId?: string;
  title?: string;
  content?: string;
  excerpt?: string;
}

export interface CreatePageAutosaveResult {
  id: string;
  parentId: string;
  title: string;
  content: string | null;
  excerpt: string | null;
  author: string;
}

export class CreatePageAutosaveService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: CreatePageAutosaveCommand): Promise<CreatePageAutosaveResult> {
    const pageId = command.pageId as string;
    const requesterId = command.requesterId as string;
    if (!pageId) throw new Error('page not found');
    if (!requesterId) throw new Error('requester required');

    const page = await this.prisma.post.findFirst({
      where: { id: pageId, type: 'PAGE' },
    });
    if (!page) throw new Error('page not found');

    const hasContent =
      (command.title != null && String(command.title).trim() !== '') ||
      (command.content != null) ||
      (command.excerpt != null);
    if (!hasContent) throw new Error('at least one of title, content, excerpt is required');

    const now = new Date();
    const title = command.title != null ? String(command.title) : page.title;
    const content = command.content != null ? String(command.content) : page.content;
    const excerpt = command.excerpt != null ? String(command.excerpt) : page.excerpt;

    await this.prisma.post.deleteMany({
      where: {
        parentId: pageId,
        authorId: requesterId,
        type: 'REVISION',
        slug: { endsWith: '-autosave' },
      },
    });

    const revision = await this.prisma.post.create({
      data: {
        authorId: requesterId,
        parentId: pageId,
        title,
        slug: title.toLowerCase().replace(/\s+/g, '-') + '-autosave',
        content,
        excerpt,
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
      excerpt: revision.excerpt,
      author: revision.authorId,
    };
  }
}
