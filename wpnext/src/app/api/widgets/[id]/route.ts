import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function serializeWidget(widget: any, context = 'view', deleted = false) {
  const instance = widget.instance ?? {};
  const rendered = `<div class="widget widget_${widget.idBase}">[${widget.idBase} widget]</div>`;

  const base = {
    id: widget.id,
    id_base: widget.idBase,
    sidebar: widget.sidebarId,
    rendered,
    instance: { raw: instance },
  };

  if (deleted) {
    return { ...base, deleted: true };
  }

  return base;
}

type Params = { params: Promise<{ id: string }> };

// ─── GET /api/widgets/[id] ───

export async function GET(req: NextRequest, { params }: Params) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const widget = await prisma.widget.findUnique({ where: { id } });
  if (!widget) return errorJson('widget not found', 404);

  return Response.json(serializeWidget(widget, context));
}

// ─── PUT /api/widgets/[id] ───

export async function PUT(req: NextRequest, { params }: Params) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const widget = await prisma.widget.findUnique({ where: { id } });
  if (!widget) return errorJson('widget not found', 404);

  const body = await req.json();

  const updateData: any = {};

  if (body.sidebar !== undefined) {
    // Ensure sidebar exists
    await prisma.sidebar.upsert({
      where: { id: body.sidebar },
      update: {},
      create: { id: body.sidebar, name: body.sidebar, status: 'active' },
    });
    updateData.sidebarId = body.sidebar;
  }

  // Build instance from body fields
  const instance: Record<string, unknown> = { ...(widget.instance as Record<string, unknown> ?? {}) };
  if (body.instance) {
    Object.assign(instance, body.instance);
  }
  for (const [key, value] of Object.entries(body)) {
    if (key.startsWith('instance_')) {
      instance[key.replace('instance_', '')] = value;
    }
  }
  if (Object.keys(instance).length > 0) {
    updateData.instance = instance;
  }

  const updated = await prisma.widget.update({
    where: { id },
    data: updateData,
  });

  return Response.json(serializeWidget(updated, 'edit'));
}

// ─── DELETE /api/widgets/[id] ───

export async function DELETE(req: NextRequest, { params }: Params) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const widget = await prisma.widget.findUnique({ where: { id } });
  if (!widget) return errorJson('widget not found', 404);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');

  if (force === 'true') {
    // Permanently delete
    await prisma.widget.delete({ where: { id } });
    return Response.json(serializeWidget(widget, 'edit', true));
  } else {
    // Move to wp_inactive_widgets
    const inactiveSidebar = 'wp_inactive_widgets';
    await prisma.sidebar.upsert({
      where: { id: inactiveSidebar },
      update: {},
      create: { id: inactiveSidebar, name: 'Inactive Widgets', status: 'inactive' },
    });

    const updated = await prisma.widget.update({
      where: { id },
      data: { sidebarId: inactiveSidebar },
    });

    return Response.json(serializeWidget(updated, 'edit'));
  }
}
