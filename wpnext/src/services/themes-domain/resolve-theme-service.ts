import { PrismaClient } from '@generated/prisma';

export interface ResolveThemeCommand {
  stylesheet: string;
}

export interface ResolveThemeResult {
  stylesheet: string;
  template: string;
  status: string;
  name?: string;
}

export class ResolveThemeService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveThemeCommand): Promise<ResolveThemeResult> {
    const { stylesheet } = command;
    if (!stylesheet || stylesheet.trim() === '') {
      throw new Error('theme not found');
    }

    const theme = await this.prisma.theme.findUnique({
      where: { id: stylesheet },
    });

    if (!theme) {
      throw new Error('theme not found');
    }

    return {
      stylesheet: theme.stylesheet,
      template: theme.template,
      status: theme.status,
      name: theme.name,
    };
  }
}
