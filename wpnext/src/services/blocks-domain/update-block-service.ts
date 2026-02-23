import { PrismaClient } from '@generated/prisma';

export interface UpdateBlockCommand {
  blockId: string;
  meta?: Record<string, string>;
}

export interface UpdateBlockResult {
  id: string;
}

export class UpdateBlockService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: UpdateBlockCommand): Promise<UpdateBlockResult> {
    const blockId = cmd.blockId;
    const block = await this.prisma.post.findUnique({ where: { id: blockId } });
    if (!block || block.type !== 'WP_BLOCK') {
      throw new Error('block not found');
    }

    try {
      if (cmd.meta && Object.keys(cmd.meta).length > 0) {
        for (const [metaKey, metaValue] of Object.entries(cmd.meta)) {
          await this.prisma.postMeta.upsert({
            where: { postId_metaKey: { postId: blockId, metaKey } },
            create: { postId: blockId, metaKey, metaValue },
            update: { metaValue },
          });
        }
      }
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('block not found');
      }
      throw e;
    }

    return { id: blockId };
  }
}
