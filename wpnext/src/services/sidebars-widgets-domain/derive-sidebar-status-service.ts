import { PrismaClient } from '@generated/prisma';

export interface DeriveSidebarStatusCommand {
  sidebarId?: string;
  status?: string;
}

export class DeriveSidebarStatusService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: DeriveSidebarStatusCommand): Promise<unknown> {
    const sidebarId = cmd.sidebarId ?? (cmd as Record<string, unknown>)['sidebar_id'];
    if (!sidebarId) return { status: 'inactive' };
    const sidebar = await this.prisma.sidebar.findUnique({
      where: { id: String(sidebarId) },
    });
    if (!sidebar) return { status: 'inactive' };
    return { status: sidebar.status ?? 'active' };
  }
}
