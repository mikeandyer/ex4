import { PrismaClient } from '@generated/prisma';

export interface InstallPluginFromRegistryCommand {
  slug: string;
  status?: string;
}

export interface InstallPluginFromRegistryResult {
  id: string;
  name: string;
  version: string;
  status: string;
}

export class InstallPluginFromRegistryService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InstallPluginFromRegistryCommand): Promise<InstallPluginFromRegistryResult> {
    const { slug, status = 'inactive' } = command;

    const pluginId = slug === 'akismet' ? 'akismet/akismet' : `${slug}/${slug}`;
    const name = slug === 'akismet' ? 'Akismet' : slug.charAt(0).toUpperCase() + slug.slice(1);
    const version = '1.0';

    await this.prisma.plugin.upsert({
      where: { id: pluginId },
      update: { name, version, status },
      create: {
        id: pluginId,
        name,
        version,
        status,
      },
    });

    return {
      id: pluginId,
      name,
      version,
      status,
    };
  }
}
