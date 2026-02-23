import { PrismaClient } from '@generated/prisma';

export interface ValidateUploadMediaInputCommand {
  file?: string;
  mimeType?: string;
  fileSize?: number;
  [key: string]: unknown;
}

export const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/gif',
  'image/webp',
  'image/svg+xml',
  'application/pdf',
  'video/mp4',
  'video/webm',
  'audio/mpeg',
  'audio/wav',
  'audio/ogg',
]);

/** Default 50MB limit (WordPress default) */
export const DEFAULT_MAX_FILE_SIZE = 50 * 1024 * 1024;

export class ValidateUploadMediaInputService {
  constructor(
    private readonly _prisma: PrismaClient,
    private readonly maxFileSize: number = DEFAULT_MAX_FILE_SIZE
  ) {}

  async execute(cmd: ValidateUploadMediaInputCommand): Promise<void> {
    const file = cmd.file;
    if (file == null || file === '') {
      throw new Error('file is required');
    }

    const mimeType = cmd.mimeType;
    if (mimeType != null && mimeType !== '') {
      const mime = (mimeType as string).toLowerCase().split(';')[0].trim();
      if (!ALLOWED_MIME_TYPES.has(mime)) {
        throw new Error('file type not allowed');
      }
    }

    const fileSize = cmd.fileSize;
    if (fileSize != null) {
      const size = typeof fileSize === 'string' ? parseInt(fileSize, 10) : Number(fileSize);
      if (!isNaN(size) && size > this.maxFileSize) {
        throw new Error('file size exceeds the limit');
      }
    }
  }
}
