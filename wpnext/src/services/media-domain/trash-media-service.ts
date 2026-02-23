import { PrismaClient } from '@generated/prisma';

export interface TrashMediaCommand {
  mediaId?: string | null;
  Media?: string | null;
  media?: string | null;
}

export class TrashMediaService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: TrashMediaCommand): Promise<{ id: string }> {
    const mediaId = command.mediaId ?? command.Media ?? command.media;
    if (!mediaId) throw new Error('media not found');

    const media = await this.prisma.post.findFirst({
      where: { id: mediaId, type: 'ATTACHMENT' },
    });
    if (!media) throw new Error('media not found');

    await this.prisma.post.update({
      where: { id: mediaId },
      data: { status: 'TRASH' as any },
    });

    return { id: mediaId };
  }
}
