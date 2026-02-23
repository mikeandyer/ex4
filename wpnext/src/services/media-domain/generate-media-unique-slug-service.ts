import { PrismaClient } from '@generated/prisma';

export interface GenerateMediaUniqueSlugCommand {
  mediaId?: string;
  fileName?: string;
}

function toSlug(s: string): string {
  const base = s.replace(/\.[^.]+$/, ''); // strip extension
  return base
    .toLowerCase()
    .replace(/[^a-z0-9\s-]/g, '')
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-')
    .replace(/^-|-$/g, '');
}

export class GenerateMediaUniqueSlugService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: GenerateMediaUniqueSlugCommand): Promise<void> {
    const mediaId = command.mediaId as string;
    if (!mediaId) throw new Error('media not found');

    const media = await this.prisma.post.findFirst({
      where: { id: mediaId, type: 'ATTACHMENT' },
    });
    if (!media) throw new Error('media not found');

    const fileName = command.fileName;
    if (!fileName || String(fileName).trim().length === 0) {
      throw new Error('file name is required');
    }

    let baseSlug = toSlug(String(fileName));
    if (!baseSlug) throw new Error('generated slug cannot be empty');

    let slug = baseSlug;
    const existing = await this.prisma.post.findFirst({
      where: {
        slug,
        type: 'ATTACHMENT',
        id: { not: mediaId },
      },
    });
    if (existing) slug = `${baseSlug}-2`;

    await this.prisma.post.update({
      where: { id: mediaId },
      data: { slug },
    });
  }
}
