import { PrismaClient } from '@generated/prisma';

export interface ReadAllSettingsCommand {
  requester_id?: string | null;
  requester_role?: string | null;
}

export interface ReadAllSettingsResult {
  [key: string]: string | number | boolean | null;
}

export class ReadAllSettingsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ReadAllSettingsCommand): Promise<ReadAllSettingsResult> {
    const options = await this.prisma.option.findMany();
    const result: ReadAllSettingsResult = {};

    for (const opt of options) {
      const apiKey = opt.optionName;
      let value: string | number | boolean | null = opt.optionValue;

      if (value !== null) {
        if (value === 'true') value = true;
        else if (value === 'false') value = false;
        else if (/^\d+$/.test(value)) value = parseInt(value, 10);
      }

      result[apiKey] = value;
    }

    return result;
  }
}
