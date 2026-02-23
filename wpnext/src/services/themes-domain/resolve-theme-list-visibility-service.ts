import { PrismaClient } from '@generated/prisma';

export interface ResolveThemeListVisibilityCommand {
  requester_role: string;
  requested_status?: string;
}

export interface ResolveThemeListVisibilityResult {
  items: { stylesheet: string; status: string }[];
  total?: number;
}

export class ResolveThemeListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveThemeListVisibilityCommand): Promise<ResolveThemeListVisibilityResult> {
    const { requester_role, requested_status } = command;

    const isAdmin = requester_role === 'ADMINISTRATOR';

    let whereStatus: string | undefined;
    if (requested_status) {
      if (requested_status !== 'active' && requested_status !== 'inactive') {
        throw new Error('invalid requested_status');
      }
      whereStatus = requested_status;
    } else if (!isAdmin) {
      whereStatus = 'active';
    }

    const themes = await this.prisma.theme.findMany({
      where: whereStatus ? { status: whereStatus } : {},
      orderBy: { stylesheet: 'asc' },
    });

    const items = themes.map((t) => ({ stylesheet: t.stylesheet, status: t.status }));
    return { items, total: items.length };
  }
}
