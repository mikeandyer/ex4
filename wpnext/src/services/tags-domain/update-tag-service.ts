import { PrismaClient } from '@generated/prisma';

export interface UpdateTagCommand {
  tagId: string;
  slug?: string;
}

export interface UpdateTagResult {
  id: string;
}

export class UpdateTagService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: UpdateTagCommand): Promise<UpdateTagResult> {
    const tagId = cmd.tagId;
    const term = await this.prisma.term.findUnique({
      where: { id: tagId, taxonomy: 'TAG' as any },
    });
    if (!term) {
      throw new Error('tag not found');
    }

    try {
    if (cmd.slug != null) {
      let slug = cmd.slug;
      for (let i = 2; ; i++) {
        const existing = await this.prisma.term.findUnique({
          where: { slug_taxonomy: { slug, taxonomy: 'TAG' as any } },
        });
        if (!existing || existing.id === tagId) break;
        slug = `${cmd.slug}-${i}`;
      }
      await this.prisma.term.update({
        where: { id: tagId },
        data: { slug },
      });
    }
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('tag not found');
      }
      throw e;
    }

    return { id: tagId };
  }
}
