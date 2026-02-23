import { PrismaClient } from '@generated/prisma';

export interface QueryFontFaceCommand {
  fontFaceId?: string;
  fontFamilyId?: string;
}

export class QueryFontFaceService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryFontFaceCommand): Promise<unknown> {
    const fontFaceId = cmd.fontFaceId;
    const fontFamilyId = cmd.fontFamilyId;
    if (!fontFamilyId) throw new Error('font family not found');
    const fontFamily = await this.prisma.fontFamily.findUnique({
      where: { id: fontFamilyId },
    });
    if (!fontFamily) throw new Error('font family not found');
    if (!fontFaceId) throw new Error('font face not found');
    const fontFace = await this.prisma.fontFace.findUnique({
      where: { id: fontFaceId },
    });
    if (!fontFace) throw new Error('font face not found');
    if (fontFace.fontFamilyId !== fontFamilyId) throw new Error('font face not found');
    return {
      id: fontFace.id,
      parent: fontFace.fontFamilyId,
      fontFaceSettings: {
        fontFamily: fontFace.fontFamilyCss,
        src: fontFace.src,
        fontStyle: fontFace.fontStyle ?? 'normal',
        fontWeight: fontFace.fontWeight ?? '400',
      },
    };
  }
}
