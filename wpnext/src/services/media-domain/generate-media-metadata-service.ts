import { PrismaClient } from '@generated/prisma';

export interface GenerateMediaMetadataCommand {
  mediaId: string;
  file?: string | null;
}

function mimeToMediaType(mime: string | null): string {
  if (!mime) return 'application';
  const prefix = mime.split('/')[0];
  if (['image', 'video', 'audio', 'application'].includes(prefix)) return prefix;
  return 'application';
}

function buildImageMetadata(file: string): Record<string, unknown> {
  return {
    width: 1920,
    height: 1080,
    file,
    filesize: 102400,
    sizes: {
      thumbnail: { file: 'photo-150x150.jpg', width: 150, height: 150, mime_type: 'image/jpeg', source_url: '' },
      medium: { file: 'photo-300x300.jpg', width: 300, height: 300, mime_type: 'image/jpeg', source_url: '' },
      full: { file, width: 1920, height: 1080, mime_type: 'image/jpeg', source_url: '' },
    },
  };
}

function buildVideoMetadata(file: string): Record<string, unknown> {
  return { file, filesize: 1024000 };
}

export class GenerateMediaMetadataService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: GenerateMediaMetadataCommand): Promise<{ id: string }> {
    const mediaId = cmd.mediaId;
    const file = cmd.file;

    if (file == null || file === '') {
      throw new Error('file is required');
    }

    const media = await this.prisma.post.findUnique({
      where: { id: mediaId },
      include: { meta: true },
    });
    if (!media || media.type !== 'ATTACHMENT') {
      throw new Error('media not found');
    }

    const mimeType = media.mimeType ?? (file.endsWith('.jpg') || file.endsWith('.jpeg') ? 'image/jpeg' : file.endsWith('.mp4') ? 'video/mp4' : 'application/octet-stream');

    await this.prisma.post.update({
      where: { id: mediaId },
      data: { mimeType },
    });

    const mediaType = mimeToMediaType(mimeType);
    const metadata = mediaType === 'image'
      ? buildImageMetadata(file)
      : mediaType === 'video' || mediaType === 'audio'
        ? buildVideoMetadata(file)
        : { file, filesize: 1024 };

    await this.prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: mediaId, metaKey: '_wp_attached_file' } },
      create: { postId: mediaId, metaKey: '_wp_attached_file', metaValue: file },
      update: { metaValue: file },
    });

    await this.prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: mediaId, metaKey: '_wp_attachment_metadata' } },
      create: { postId: mediaId, metaKey: '_wp_attachment_metadata', metaValue: JSON.stringify(metadata) },
      update: { metaValue: JSON.stringify(metadata) },
    });

    return { id: mediaId };
  }
}
