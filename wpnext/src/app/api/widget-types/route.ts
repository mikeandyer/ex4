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

// ─── GET /api/widget-types ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const widgetTypes = await prisma.widgetType.findMany({
    orderBy: { name: 'asc' },
  });

  return Response.json(widgetTypes.map((wt) => serializeWidgetType(wt, context)));
}
