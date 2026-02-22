import { PrismaClient } from '@generated/prisma';

export interface QueryPageCommand {
  pageId?: string;
  頁面?: string;
}

export class QueryPageService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryPageCommand): Promise<unknown> {
    const pageId = cmd.pageId ?? cmd['頁面'] ?? cmd['pageRef'];
    if (!pageId) throw new Error('page not found');
    const page = await this.prisma.post.findFirst({
      where: { id: pageId, type: 'PAGE' },
      include: { author: true },
    });
    if (!page) throw new Error('page not found');
    return {
      id: page.id,
      title: page.title,
      slug: page.slug,
      status: page.status,
      content: page.content,
      password: page.password,
      authorId: page.authorId,
      author: page.author,
    };
  }
}
