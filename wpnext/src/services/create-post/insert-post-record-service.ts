import { PrismaClient } from '@generated/prisma';

export interface InsertPostRecordCommand {
  postId: string;
  title: string;
  authorId: string;
  status?: string;
  sticky?: boolean;
  format?: string;
  password?: string;
  date?: string;
  content?: string;
  excerpt?: string;
  commentStatus?: string;
  pingStatus?: string;
}

export interface InsertPostRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE',
  pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH',
};

const FORMAT_MAP: Record<string, string> = {
  standard: 'STANDARD', aside: 'ASIDE', chat: 'CHAT',
  gallery: 'GALLERY', link: 'LINK', image: 'IMAGE',
  quote: 'QUOTE', status: 'STATUS', video: 'VIDEO', audio: 'AUDIO',
};

export class InsertPostRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertPostRecordCommand): Promise<InsertPostRecordResult> {
    const status = STATUS_MAP[command.status ?? 'draft'] ?? 'DRAFT';
    const format = FORMAT_MAP[command.format ?? 'standard'] ?? 'STANDARD';

    const post = await this.prisma.post.create({
      data: {
        authorId: command.authorId,
        title: command.title,
        slug: '',
        status: status as any,
        type: 'POST' as any,
        format: format as any,
        commentStatus: 'OPEN' as any,
        pingStatus: 'OPEN' as any,
        sticky: command.sticky ?? false,
        password: command.password ?? null,
        content: command.content ?? '',
        excerpt: command.excerpt ?? '',
        publishedAt: command.date
          ? new Date(command.date.endsWith('Z') || /[+-]\d{2}:\d{2}$/.test(command.date) ? command.date : command.date + 'Z')
          : null,
      },
    });

    return {
      id: post.id,
      statusCode: 201,
      location: `/api/posts/${post.id}`,
    };
  }
}
