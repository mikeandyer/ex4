import { PrismaClient } from '@generated/prisma';

export interface ValidateCreateWidgetInputCommand {
  id_base?: string;
  sidebar?: string;
  [key: string]: unknown;
}

export class ValidateCreateWidgetInputService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(cmd: ValidateCreateWidgetInputCommand): Promise<void> {
    const idBase = cmd.id_base;
    if (idBase == null || (typeof idBase === 'string' && idBase.trim() === '')) {
      throw new Error('id_base is required');
    }

    const sidebar = cmd.sidebar;
    if (sidebar == null || (typeof sidebar === 'string' && sidebar.trim() === '')) {
      throw new Error('sidebar is required');
    }
  }
}
