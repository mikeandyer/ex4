import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function isAdministrator(role: string): boolean {
  return role === 'ADMINISTRATOR';
}

function serializeSidebar(
  sidebar: {
    id: string;
    name: string;
    description: string;
    class: string;
    beforeWidget: string;
    afterWidget: string;
    beforeTitle: string;
    afterTitle: string;
    status: string;
    widgets: { id: string; sortOrder: number }[];
  },
) {
  return {
    id: sidebar.id,
    name: sidebar.name,
    description: sidebar.description,
    class: sidebar.class,
    before_widget: sidebar.beforeWidget,
    after_widget: sidebar.afterWidget,
    before_title: sidebar.beforeTitle,
    after_title: sidebar.afterTitle,
    status: sidebar.status,
    widgets: sidebar.widgets
      .sort((a, b) => a.sortOrder - b.sortOrder)
      .map((w) => w.id),
  };
}

// ─── GET /api/sidebars/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { id } = await params;

  const sidebar = await prisma.sidebar.findUnique({
    where: { id },
    include: {
      widgets: { orderBy: { sortOrder: 'asc' } },
    },
  });

  if (!sidebar) return errorJson('sidebar not found', 404);

  return Response.json(serializeSidebar(sidebar));
}

// ─── PATCH /api/sidebars/[id] ───

export async function PATCH(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { id } = await params;

  const sidebar = await prisma.sidebar.findUnique({ where: { id } });
  if (!sidebar) return errorJson('sidebar not found', 404);

  const body: Record<string, unknown> = await req.json().catch(() => ({}));
  const widgets = (body.widgets ?? []) as string[];

  // Replace widgets: delete all existing, then re-create in order
  await prisma.widget.deleteMany({ where: { sidebarId: id } });

  for (let i = 0; i < widgets.length; i++) {
    const widgetId = widgets[i];
    const idBase = widgetId.replace(/-\d+$/, '');
    await prisma.widget.create({
      data: {
        id: widgetId,
        idBase,
        sidebarId: id,
        sortOrder: i,
      },
    });
  }

  const updated = await prisma.sidebar.findUnique({
    where: { id },
    include: {
      widgets: { orderBy: { sortOrder: 'asc' } },
    },
  });

  return Response.json(serializeSidebar(updated!));
}
