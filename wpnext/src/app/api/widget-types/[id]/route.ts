import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function serializeWidgetType(wt: any, context = 'view') {
  const base = {
    id: wt.id,
    name: wt.name,
  };

  if (context === 'embed') {
    return base;
  }

  return {
    ...base,
    description: wt.description ?? '',
    is_multi: wt.isMulti,
    classname: wt.classname ?? '',
  };
}

type Params = { params: Promise<{ id: string }> };

// ─── GET /api/widget-types/[id] ───

export async function GET(req: NextRequest, { params }: Params) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const widgetType = await prisma.widgetType.findUnique({ where: { id } });
  if (!widgetType) return errorJson('widget type not found', 404);

  return Response.json(serializeWidgetType(widgetType, context));
}
