import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteMediaCommand {
  mediaId?: string | null;
  Media?: string | null;
  media?: string | null;
}

export class ForceDeleteMediaService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteMediaCommand): Promise<void> {
    const mediaId = command.mediaId ?? command.Media ?? command.media;
    if (!mediaId) throw new Error('media not found');

    const media = await this.prisma.post.findFirst({
      where: { id: mediaId, type: 'ATTACHMENT' },
    });
    if (!media) throw new Error('media not found');

    try {
      await this.prisma.post.delete({
        where: { id: mediaId },
      });
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('media not found');
      }
      throw e;
    }
  }
}
