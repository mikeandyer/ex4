import { PrismaClient } from '@generated/prisma';

export interface CreateNavigationAutosaveCommand {
  navigationId?: string;
  requesterId?: string;
  title?: string;
  content?: string;
}

export interface CreateNavigationAutosaveResult {
  id: string;
  parentId: string;
  title: string;
  content: string | null;
  author: string;
}

export class CreateNavigationAutosaveService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: CreateNavigationAutosaveCommand): Promise<CreateNavigationAutosaveResult> {
    const navigationId = command.navigationId as string;
    const requesterId = command.requesterId as string;
    if (!navigationId) throw new Error('navigation not found');
    if (!requesterId) throw new Error('requester required');

    const parent = await this.prisma.post.findFirst({
      where: { id: navigationId, type: 'WP_NAVIGATION' },
    });
    if (!parent) throw new Error('navigation not found');

    const hasContent =
      (command.title != null && String(command.title).trim() !== '') ||
      (command.content != null);
    if (!hasContent) throw new Error('at least one of title, content is required');

    const now = new Date();
    const title = command.title != null ? String(command.title) : parent.title;
    const content = command.content != null ? String(command.content) : parent.content;

    const existingAutosave = await this.prisma.post.findFirst({
      where: {
        parentId: navigationId,
        authorId: requesterId,
        type: 'REVISION',
        meta: { some: { metaKey: 'is_autosave', metaValue: 'true' } },
      },
    });

    let autosave;

    if (existingAutosave) {
      autosave = await this.prisma.post.update({
        where: { id: existingAutosave.id },
        data: {
          title,
          content,
          updatedAt: now,
          updatedAtGmt: now,
        },
      });
    } else {
      autosave = await this.prisma.post.create({
        data: {
          authorId: requesterId,
          title,
          slug: `${parent.slug}-autosave-v1`,
          content,
          status: 'INHERIT',
          type: 'REVISION',
          parentId: navigationId,
          createdAt: now,
          createdAtGmt: now,
        },
      });
      await this.prisma.postMeta.create({
        data: {
          postId: autosave.id,
          metaKey: 'is_autosave',
          metaValue: 'true',
        },
      });
    }

    return {
      id: autosave.id,
      parentId: autosave.parentId!,
      title: autosave.title,
      content: autosave.content,
      author: autosave.authorId,
    };
  }
}
