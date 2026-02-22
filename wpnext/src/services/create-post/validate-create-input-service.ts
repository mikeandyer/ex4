import { PrismaClient } from '@generated/prisma';

export interface ValidateCreateInputCommand {
  title?: string;
  titleLength?: number;
  format?: string;
  categoryIds?: (string | number)[];
  tagIds?: (string | number)[];
  status?: string;
  date?: string;
  password?: string;
  sticky?: boolean;
}

const VALID_FORMATS = new Set([
  'standard', 'aside', 'chat', 'gallery', 'link',
  'image', 'quote', 'status', 'video', 'audio',
]);

export class ValidateCreateInputService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ValidateCreateInputCommand): Promise<void> {
    if (!command.title || command.title.length === 0) {
      throw new Error('title is required');
    }

    if (command.title.length > 200) {
      throw new Error('title must not exceed 200 characters');
    }

    if (command.format && !VALID_FORMATS.has(command.format.toLowerCase())) {
      throw new Error('invalid post format');
    }

    if (command.categoryIds && command.categoryIds.length > 0) {
      for (const id of command.categoryIds) {
        const term = await this.prisma.term.findFirst({
          where: { id: String(id), taxonomy: 'CATEGORY' },
        });
        if (!term) {
          throw new Error('invalid term id');
        }
      }
    }

    if (command.tagIds && command.tagIds.length > 0) {
      for (const id of command.tagIds) {
        const term = await this.prisma.term.findFirst({
          where: { id: String(id), taxonomy: 'TAG' },
        });
        if (!term) {
          throw new Error('invalid term id');
        }
      }
    }

    if (command.status === 'future' && !command.date) {
      throw new Error('date is required for future status');
    }

    if (command.password && command.sticky) {
      throw new Error('password and sticky are mutually exclusive');
    }
  }
}
