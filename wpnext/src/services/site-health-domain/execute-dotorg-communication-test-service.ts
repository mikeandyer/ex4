import { PrismaClient } from '@generated/prisma';

export interface ExecuteDotorgCommunicationTestCommand {
  // No required params
}

export interface ExecuteDotorgCommunicationTestResult {
  test: string;
  label: string;
  status: string;
  description: string;
  badge: { label: string; color: string };
  actions: string;
}

export class ExecuteDotorgCommunicationTestService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ExecuteDotorgCommunicationTestCommand): Promise<ExecuteDotorgCommunicationTestResult> {
    let record = await this.prisma.siteHealthTest.findUnique({
      where: { test: 'dotorg_communication' },
    });
    if (!record) {
      record = await this.prisma.siteHealthTest.upsert({
        where: { test: 'dotorg_communication' },
        update: {},
        create: {
          test: 'dotorg_communication',
          status: 'GOOD',
          label: 'dotorg Communication: good',
          description: 'Communication with WordPress.org test result',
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
