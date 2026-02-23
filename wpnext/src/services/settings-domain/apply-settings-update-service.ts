import { PrismaClient } from '@generated/prisma';

const SETTING_KEYS = [
  'title', 'description', 'url', 'email', 'timezone',
  'date_format', 'time_format', 'start_of_week', 'language',
  'use_smilies', 'default_category', 'default_post_format',
  'posts_per_page', 'show_on_front', 'page_on_front',
  'page_for_posts', 'default_ping_status', 'default_comment_status',
  'site_logo', 'site_icon',
];

const INTEGER_FIELDS = new Set([
  'start_of_week', 'default_category', 'posts_per_page',
  'page_on_front', 'page_for_posts', 'site_logo', 'site_icon',
]);

const BOOLEAN_FIELDS = new Set(['use_smilies']);

export interface ApplySettingsUpdateCommand {
  title?: string;
  description?: string;
  timezone?: string;
  site_logo?: number;
  site_icon?: number;
  [key: string]: unknown;
}

export type ApplySettingsUpdateResult = Record<string, string | number | boolean | null>;

function buildSettingsResponse(options: { optionName: string; optionValue: string | null }[]): ApplySettingsUpdateResult {
  const map = new Map(options.map((o) => [o.optionName, o.optionValue]));
  const result: ApplySettingsUpdateResult = {};
  for (const key of SETTING_KEYS) {
    const value = map.get(key);
    if (value === undefined || value === null) {
      result[key] = null;
    } else if (INTEGER_FIELDS.has(key)) {
      result[key] = parseInt(value, 10);
    } else if (BOOLEAN_FIELDS.has(key)) {
      result[key] = value === 'true' || value === '1';
    } else {
      result[key] = value;
    }
  }
  return result;
}

export class ApplySettingsUpdateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplySettingsUpdateCommand): Promise<ApplySettingsUpdateResult> {
    const hasAny = SETTING_KEYS.some((k) => command[k] !== undefined);
    if (!hasAny) {
      throw new Error('at least one setting field is required');
    }

    for (const key of SETTING_KEYS) {
      if (command[key] === undefined) continue;
      const value = String(command[key] ?? '');
      await this.prisma.option.upsert({
        where: { optionName: key },
        update: { optionValue: value },
        create: { optionName: key, optionValue: value, autoload: true },
      });
    }

    const options = await this.prisma.option.findMany({
      where: { optionName: { in: SETTING_KEYS } },
    });
    return buildSettingsResponse(options);
  }
}
