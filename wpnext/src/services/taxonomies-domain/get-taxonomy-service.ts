import { PrismaClient } from '@generated/prisma';

export interface GetTaxonomyCommand {
  slug: string;
  context?: string;
}

export interface GetTaxonomyResult {
  name: string;
  slug: string;
  description?: string;
  hierarchical?: boolean;
  types?: string[];
  rest_base?: string;
  rest_namespace?: string;
  capabilities?: Record<string, unknown>;
  labels?: Record<string, unknown>;
  show_cloud?: boolean;
  visibility?: Record<string, unknown>;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export class GetTaxonomyService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: GetTaxonomyCommand): Promise<GetTaxonomyResult> {
    const { slug, context = 'view' } = command;

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context');
    }

    const option = await this.prisma.option.findUnique({
      where: { optionName: `registered_taxonomy_${slug}` },
    });

    if (!option || !option.optionValue) {
      throw new Error('taxonomy not found');
    }

    const taxData = JSON.parse(option.optionValue) as Record<string, unknown>;

    if (context === 'embed') {
      return {
        name: taxData['name'] as string,
        slug: taxData['slug'] as string,
        rest_base: (taxData['rest_base'] ?? taxData['slug']) as string,
        rest_namespace: (taxData['rest_namespace'] ?? 'wp/v2') as string,
      };
    }

    const base: GetTaxonomyResult = {
      name: taxData['name'] as string,
      slug: taxData['slug'] as string,
      description: (taxData['description'] ?? '') as string,
      hierarchical: taxData['hierarchical'] as boolean,
      types: (taxData['types'] ?? []) as string[],
      rest_base: (taxData['rest_base'] ?? taxData['slug']) as string,
      rest_namespace: (taxData['rest_namespace'] ?? 'wp/v2') as string,
    };

    if (context === 'edit') {
      return {
        ...base,
        capabilities: {},
        labels: {},
        show_cloud: false,
        visibility: {},
      };
    }

    return base;
  }
}
