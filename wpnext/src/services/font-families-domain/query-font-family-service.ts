import { PrismaClient } from '@generated/prisma';

export interface QueryFontFamilyCommand {
  fontFamilyId: string;
  context: string;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export interface QueryFontFamilyResult {
  id: string;
  themeJsonVersion: number;
  fontFamilySettings: {
    name: string;
    slug: string;
    fontFamily: string;
  };
  fontFaces: Array<Record<string, unknown>>;
}

export class QueryFontFamilyService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryFontFamilyCommand): Promise<QueryFontFamilyResult> {
    const { fontFamilyId, context } = cmd;

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context parameter');
    }

    const font = await this.prisma.fontFamily.findFirst({
      where: { id: fontFamilyId },
      include: { fontFaces: true },
    });

    if (!font) {
      const bySlug = await this.prisma.fontFamily.findUnique({
        where: { slug: fontFamilyId },
        include: { fontFaces: true },
      });
      if (!bySlug) {
        throw new Error('font family not found');
      }
      return this.buildResult(bySlug);
    }

    return this.buildResult(font);
  }

  private buildResult(font: {
    id: string;
    name: string;
    slug: string;
    fontFamily: string;
    themeJsonVersion: number;
    fontFaces: Array<{
      id: string;
      fontFamilyCss: string;
      src: string;
      fontStyle: string | null;
      fontWeight: string | null;
    }>;
  }): QueryFontFamilyResult {
    const fontFaces = font.fontFaces.map((f) => ({
      id: f.id,
      fontFamily: f.fontFamilyCss,
      src: f.src,
      fontStyle: f.fontStyle ?? 'normal',
      fontWeight: f.fontWeight ?? '400',
    }));

    return {
      id: font.id,
      themeJsonVersion: font.themeJsonVersion,
      fontFamilySettings: {
        name: font.name,
        slug: font.slug,
        fontFamily: font.fontFamily,
      },
      fontFaces,
      font_faces: fontFaces,
    };
  }
}
