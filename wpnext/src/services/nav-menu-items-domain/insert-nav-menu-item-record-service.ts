import { PrismaClient } from '@generated/prisma';

export interface InsertNavMenuItemRecordCommand {
  type?: string;
  menus?: string;
  title: string;
  url?: string;
  parent?: string | null;
  menuOrder?: number;
}

export interface InsertNavMenuItemRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'item';
}

export class InsertNavMenuItemRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertNavMenuItemRecordCommand): Promise<InsertNavMenuItemRecordResult> {
    if (!command.title || command.title.trim() === '') {
      throw new Error('title is required');
    }
    const authorId = (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No author');

    let slug = toSlug(command.title);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.post.findUnique({
        where: { slug_type: { slug, type: 'NAV_MENU_ITEM' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.title)}-${i}`;
    }

    const content = command.url ?? '';
    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: command.title,
        slug,
        status: 'PUBLISH' as any,
        type: 'NAV_MENU_ITEM' as any,
        format: 'STANDARD' as any,
        commentStatus: 'OPEN' as any,
        pingStatus: 'OPEN' as any,
        content,
        parentId: command.parent && command.parent !== '0' ? command.parent : null,
        menuOrder: command.menuOrder ?? 0,
      },
    });

    if (command.menus) {
      await this.prisma.termRelationship.upsert({
        where: { postId_termId: { postId: post.id, termId: command.menus } },
        create: { postId: post.id, termId: command.menus },
        update: {},
      });
    }

    return {
      id: post.id,
      statusCode: 201,
      location: `/api/nav-menu-items/${post.id}`,
    };
  }
}
