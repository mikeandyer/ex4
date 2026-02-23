import { PrismaClient } from '@generated/prisma';

export interface ApplyBlockRevisionQueryFiltersCommand {
  parentBlockId?: string;
  search?: string;
  include?: string[];
  exclude?: string[];
  [key: string]: unknown;
}

export interface ApplyBlockRevisionQueryFiltersResult {
  revisionIds?: string[];
}

export class ApplyBlockRevisionQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: ApplyBlockRevisionQueryFiltersCommand): Promise<ApplyBlockRevisionQueryFiltersResult> {
    const parentBlockId = cmd.parentBlockId;
    if (!parentBlockId) {
      return { revisionIds: [] };
    }

    const revisions = await this.prisma.post.findMany({
      where: {
        type: 'REVISION' as any,
        parentId: parentBlockId,
      },
      select: { id: true },
    });
    let ids: string[] = revisions.map((r: { id: string }) => r.id);

    const excludeRaw = cmd.exclude as string | string[] | undefined;
    const exclude: string[] = Array.isArray(excludeRaw)
      ? excludeRaw
      : typeof excludeRaw === 'string'
        ? excludeRaw.split(',').map((s: string) => s.trim()).filter(Boolean)
        : [];
    if (exclude.length) {
      ids = ids.filter((id: string) => !exclude.includes(id));
    }
    const includeRaw = cmd.include as string | string[] | undefined;
    const include: string[] = Array.isArray(includeRaw)
      ? includeRaw
      : typeof includeRaw === 'string'
        ? includeRaw.split(',').map((s: string) => s.trim()).filter(Boolean)
        : [];
    if (include.length) {
      ids = ids.filter((id: string) => include.includes(id));
    }

    return { revisionIds: ids };
  }
}
