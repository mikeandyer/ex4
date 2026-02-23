import { PrismaClient } from '@generated/prisma';

export interface CreatePostAutosaveCommand {
  postId?: string;
  requesterId?: string;
  title?: string;
  content?: string;
  excerpt?: string;
}

export interface CreatePostAutosaveResult {
  id: string;
  parentId: string;
  title: string;
  content: string | null;
  excerpt: string | null;
  author: string;
}

export class CreatePostAutosaveService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: CreatePostAutosaveCommand): Promise<CreatePostAutosaveResult> {
    const postId = command.postId as string;
    const requesterId = command.requesterId as string;
    if (!postId) throw new Error('post not found');
    if (!requesterId) throw new Error('requester required');

    const post = await this.prisma.post.findFirst({
      where: { id: postId, type: 'POST' },
    });
    if (!post) throw new Error('post not found');

    const hasContent =
      (command.title != null && String(command.title).trim() !== '') ||
      (command.content != null) ||
      (command.excerpt != null);
    if (!hasContent) throw new Error('at least one of title, content, excerpt is required');

    const now = new Date();
    const title = command.title != null ? String(command.title) : post.title;
    const content = command.content != null ? String(command.content) : post.content;
    const excerpt = command.excerpt != null ? String(command.excerpt) : post.excerpt;

    await this.prisma.post.deleteMany({
      where: {
        parentId: postId,
        authorId: requesterId,
        type: 'REVISION',
        slug: { endsWith: '-autosave' },
      },
    });

    const revision = await this.prisma.post.create({
      data: {
        authorId: requesterId,
        parentId: postId,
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
