import { PrismaClient } from '@generated/prisma';

export interface ExecuteBackgroundUpdatesTestCommand {
  // No required params
}

export interface ExecuteBackgroundUpdatesTestResult {
  test: string;
  label: string;
  status: string;
  description: string;
  badge: { label: string; color: string };
  actions: string;
}

export class ExecuteBackgroundUpdatesTestService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ExecuteBackgroundUpdatesTestCommand): Promise<ExecuteBackgroundUpdatesTestResult> {
    let record = await this.prisma.siteHealthTest.findUnique({
      where: { test: 'background_updates' },
    });
    if (!record) {
      record = await this.prisma.siteHealthTest.upsert({
        where: { test: 'background_updates' },
        update: {},
        create: {
          test: 'background_updates',
          status: 'GOOD',
          label: 'Background Updates: good',
          description: 'Background updates test result',
          badgeLabel: 'Security',
          badgeColor: 'blue',
          actions: '',
        },
      });
    }
    return {
      test: record.test,
      label: record.label,
      status: record.status.toLowerCase(),
      description: record.description,
      badge: { label: record.badgeLabel, color: record.badgeColor },
      actions: record.actions,
    };
  }
}
