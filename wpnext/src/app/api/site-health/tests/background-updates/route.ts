import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

// ─── GET /api/site-health/tests/background-updates ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const test = await prisma.siteHealthTest.findUnique({
    where: { test: 'background_updates' },
  });

  if (!test) {
    return Response.json({
      test: 'background_updates',
      status: 'good',
      label: 'Your site can perform updates automatically',
      description: '<p>Your site is configured to automatically update.</p>',
      badge: { label: 'Security', color: 'blue' },
      actions: '',
    });
  }

  return Response.json({
    test: test.test,
    status: test.status.toLowerCase(),
    label: test.label,
    description: test.description,
    badge: {
      label: test.badgeLabel,
      color: test.badgeColor,
    },
    actions: test.actions,
  });
}
