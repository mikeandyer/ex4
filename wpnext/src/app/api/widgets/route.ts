import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function serializeWidget(widget: any, context = 'view') {
  const instance = widget.instance ?? {};
  const rendered = `<div class="widget widget_${widget.idBase}">[${widget.idBase} widget]</div>`;

  const base = {
    id: widget.id,
    id_base: widget.idBase,
    sidebar: widget.sidebarId,
    rendered,
  };

  if (context === 'embed') {
    return {
      id: base.id,
      id_base: base.id_base,
      sidebar: base.sidebar,
    };
  }

  return {
    ...base,
    instance: { raw: instance },
  };
}

async function generateWidgetId(idBase: string): Promise<string> {
  // Find all existing widgets with this id_base
  const existing = await prisma.widget.findMany({
    where: { idBase },
    select: { id: true },
  });

  const usedNumbers = existing.map((w) => {
    const match = w.id.match(new RegExp(`^${idBase}-(\\d+)$`));
    return match ? parseInt(match[1]) : 0;
  });

  const maxNum = usedNumbers.length > 0 ? Math.max(...usedNumbers) : 1;
  return `${idBase}-${maxNum + 1}`;
}

// ─── GET /api/widgets ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const sidebarFilter = searchParams.get('sidebar');

  const where: any = {};
  if (sidebarFilter) {
    where.sidebarId = sidebarFilter;
  }

  const widgets = await prisma.widget.findMany({
    where,
    orderBy: [{ sidebarId: 'asc' }, { sortOrder: 'asc' }],
  });

  return Response.json(widgets.map((w) => serializeWidget(w, context)));
}

// ─── POST /api/widgets ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const body = await req.json();

  if (!body.id_base || body.id_base.trim() === '') {
    return errorJson('id_base is required', 400);
  }
  if (!body.sidebar || body.sidebar.trim() === '') {
    return errorJson('sidebar is required', 400);
  }

  // Ensure sidebar exists
  await prisma.sidebar.upsert({
    where: { id: body.sidebar },
    update: {},
    create: { id: body.sidebar, name: body.sidebar, status: 'active' },
  });

  // Build instance from body
  const instance: Record<string, unknown> = {};
  if (body.instance) {
    Object.assign(instance, body.instance);
  }
  // Support instance_title, instance_text etc from flat fields
  for (const [key, value] of Object.entries(body)) {
    if (key.startsWith('instance_')) {
      instance[key.replace('instance_', '')] = value;
    }
  }

  const widgetId = await generateWidgetId(body.id_base);

  const widget = await prisma.widget.create({
    data: {
      id: widgetId,
      idBase: body.id_base,
      sidebarId: body.sidebar,
      instance: Object.keys(instance).length > 0 ? instance : undefined,
      sortOrder: 0,
    },
  });

  return Response.json(serializeWidget(widget, 'edit'), { status: 201 });
}
