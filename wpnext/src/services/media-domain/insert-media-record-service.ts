import { PrismaClient } from '@generated/prisma';

export interface InsertMediaRecordCommand {
  file?: string | null;
  requesterId?: string | null;
  author?: string | null;
  title?: string | null;
  altText?: string | null;
  post?: string | null;
  mimeType?: string | null;
}

export interface InsertMediaRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

function toSlug(file: string): string {
  return file
    .replace(/\.[^.]+$/, '')
    .replace(/[^a-z0-9]+/gi, '-')
    .toLowerCase()
    .replace(/^-|-$/g, '') || 'media';
}

function mimeFromFile(file: string): string {
  const ext = file.split('.').pop()?.toLowerCase();
  const map: Record<string, string> = {
    jpg: 'image/jpeg',
    jpeg: 'image/jpeg',
    png: 'image/png',
    gif: 'image/gif',
    webp: 'image/webp',
    mp4: 'video/mp4',
    mp3: 'audio/mpeg',
    pdf: 'application/pdf',
  };
  return ext && map[ext] ? map[ext] : 'application/octet-stream';
}

export class InsertMediaRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertMediaRecordCommand): Promise<InsertMediaRecordResult> {
    const file = command.file;
    if (file == null || file === '') {
      throw new Error('file is required');
    }

    const authorRef = command.author ?? command.requesterId;
    const resolvedAuthorId = authorRef
      ? (await this.prisma.user.findFirst({ where: { id: authorRef } }))?.id ??
        (await this.prisma.user.findFirst({ where: { username: String(authorRef).toLowerCase() } }))?.id ??
        (await this.prisma.user.findFirst())?.id
      : (await this.prisma.user.findFirst())?.id;
    if (!resolvedAuthorId) throw new Error('No author');

    const title = command.title ?? file.replace(/\.[^.]+$/, '');
    const mimeType = command.mimeType ?? mimeFromFile(file);

    let slug = toSlug(file);
    let slugCounter = 2;
    for (;;) {
      const existing = await this.prisma.post.findFirst({
        where: { slug, type: 'ATTACHMENT' },
      });
      if (!existing) break;
      slug = `${toSlug(file)}-${slugCounter++}`;
    }

    const parentId =
      command.post != null && command.post !== ''
        ? (await this.prisma.post.findUnique({ where: { id: command.post } }))?.id ?? null
        : null;

    const post = await this.prisma.post.create({
      data: {
        authorId: resolvedAuthorId,
        title,
        slug,
        status: 'INHERIT' as any,
        type: 'ATTACHMENT' as any,
        format: 'STANDARD' as any,
        commentStatus: 'OPEN' as any,
        pingStatus: 'OPEN' as any,
        mimeType,
        parentId,
      },
    });

    await this.prisma.postMeta.create({
      data: { postId: post.id, metaKey: '_wp_attached_file', metaValue: file },
    });

    if (command.altText != null && command.altText !== '') {
      await this.prisma.postMeta.upsert({
        where: { postId_metaKey: { postId: post.id, metaKey: '_wp_attachment_image_alt' } },
        create: { postId: post.id, metaKey: '_wp_attachment_image_alt', metaValue: command.altText },
        update: { metaValue: command.altText },
      });
    }

    return {
      id: post.id,
      statusCode: 201,
      location: `/api/media/${post.id}`,
    };
  }
}
