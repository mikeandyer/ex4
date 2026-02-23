import { PrismaClient } from '@generated/prisma';
import { PostType } from '@generated/prisma';

export interface ValidateCreatePageInputCommand {
  title?: string;
  status?: string;
  date?: string;
  parent?: string;
  template?: string;
  [key: string]: unknown;
}

export class ValidateCreatePageInputService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: ValidateCreatePageInputCommand): Promise<void> {
    const title = cmd.title;
    if (title == null || (typeof title === 'string' && title.trim() === '')) {
      throw new Error('title is required');
    }

    if (typeof title === 'string' && title.length > 200) {
      throw new Error('title must not exceed 200 characters');
    }

    const status = cmd.status;
    if (status === 'future') {
      const date = cmd.date;
      if (date == null || (typeof date === 'string' && date.trim() === '')) {
        throw new Error('date is required for future status');
      }
    }

    const parent = cmd.parent;
    if (parent != null && parent !== '') {
      const parentId = String(parent);
      const parentPost = await this.prisma.post.findFirst({
        where: { id: parentId, type: PostType.PAGE },
      });
      if (!parentPost) {
        throw new Error('parent page not found');
      }
    }

    const template = cmd.template;
    if (template != null && template !== '' && template !== 'default') {
      const templateSlug = String(template).trim();
      const templatePost = await this.prisma.post.findFirst({
        where: { type: PostType.WP_TEMPLATE, slug: templateSlug },
      });
      if (!templatePost) {
        throw new Error('invalid page template');
      }
    }
  }
}
