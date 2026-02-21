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

// ─── GET /api/sidebars ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const sidebars = await prisma.sidebar.findMany({
    include: {
      widgets: {
        orderBy: { sortOrder: 'asc' },
      },
    },
    orderBy: { id: 'asc' },
  });

  return Response.json({
    items: sidebars.map(serializeSidebar),
  });
}
