import { PrismaClient } from '@generated/prisma';

export interface QueryMediaCommand {
  mediaId: string;
  requesterId?: string | null;
  requesterRole?: string | null;
}

export interface QueryMediaResult {
  allowAccess: boolean;
}

const EDITOR_PLUS = ['EDITOR', 'ADMINISTRATOR'];

export class QueryMediaService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryMediaCommand): Promise<QueryMediaResult> {
    const { mediaId, requesterId, requesterRole } = cmd;

    const media = await this.prisma.post.findFirst({
      where: { id: mediaId, type: 'ATTACHMENT' },
      include: { author: true },
    });

    if (!media) {
      throw new Error('media not found');
    }

    const status = (media.status ?? 'INHERIT').toLowerCase();

    if (status === 'inherit') {
      return { allowAccess: true };
    }

    if (status === 'trash') {
      const isUploader = media.authorId === requesterId;
      const isEditorPlus = requesterRole && EDITOR_PLUS.includes(requesterRole);
      if (isUploader || isEditorPlus) {
        return { allowAccess: true };
      }
      throw new Error('media not found');
    }

    return { allowAccess: true };
  }
}
