import { PrismaClient } from '@generated/prisma';

export interface GetAllWidgetTypesCommand {
  context?: string;
}

export class GetAllWidgetTypesService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: GetAllWidgetTypesCommand): Promise<unknown> {
    const types = await this.prisma.widgetType.findMany({
      orderBy: { id: 'asc' },
    });
    return {
      items: types.map((t) => ({
        id: t.id,
        name: t.name,
        description: t.description,
        classname: t.classname,
        is_multi: t.isMulti,
      })),
    };
  }
}
