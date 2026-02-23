import { PrismaClient } from '@generated/prisma';

export interface ApplyTaxonomyFiltersCommand {
  type?: string;
}

export interface ApplyTaxonomyFiltersResult {
  [slug: string]: {
    name: string;
    slug: string;
    description?: string;
    hierarchical?: boolean;
    types?: string[];
  };
  total?: number;
}

export class ApplyTaxonomyFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyTaxonomyFiltersCommand): Promise<ApplyTaxonomyFiltersResult> {
    const options = await this.prisma.option.findMany({
      where: { optionName: { startsWith: 'registered_taxonomy_' } },
    });

    const result: ApplyTaxonomyFiltersResult = {};

    for (const opt of options) {
      if (!opt.optionValue) continue;
      const taxData = JSON.parse(opt.optionValue) as Record<string, unknown>;
      const showInRest = taxData['show_in_rest'] ?? true;
      if (showInRest !== true && showInRest !== 'true') continue;

      const slug = taxData['slug'] as string;
      const types = (taxData['types'] ?? []) as string[];

      if (command.type) {
        const typeArr = Array.isArray(command.type) ? command.type : [command.type];
        const matches = typeArr.some((t) => types.includes(t));
        if (!matches) continue;
      }

      result[slug] = {
        name: taxData['name'] as string,
        slug,
        description: (taxData['description'] ?? '') as string,
        hierarchical: taxData['hierarchical'] as boolean,
        types,
      };
    }

    result.total = Object.keys(result).length;
    return result;
  }
}
