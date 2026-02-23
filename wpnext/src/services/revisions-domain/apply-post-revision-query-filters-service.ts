import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyPostRevisionQueryFiltersCommand {
  postId: string;
  include?: string[];
  exclude?: string[];
  search?: string;
}

export interface ApplyPostRevisionQueryFiltersResult {
  items: { id: string }[];
}

export class ApplyPostRevisionQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyPostRevisionQueryFiltersCommand): Promise<ApplyPostRevisionQueryFiltersResult> {
    const { postId, include, exclude, search } = command;

    const postIdResolved = postId;

    const where: Prisma.PostWhereInput = {
      type: 'REVISION',
      parentId: postIdResolved,
    };

    if (include?.length) {
      where.id = { in: include };
    }

    if (exclude?.length) {
      where.id = { notIn: exclude };
    }

    if (search) {
      where.OR = [
        { title: { contains: search, mode: 'insensitive' } },
        { content: { contains: search, mode: 'insensitive' } },
      ];
    }

    const items = await this.prisma.post.findMany({
      where,
      select: { id: true },
      orderBy: { updatedAt: 'desc' },
    });

    return { items };
  }
}
