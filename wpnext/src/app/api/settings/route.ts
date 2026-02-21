import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

// ─── Settings key definitions ───

const SETTING_KEYS = [
  'title', 'description', 'url', 'email', 'timezone',
  'date_format', 'time_format', 'start_of_week', 'language',
  'use_smilies', 'default_category', 'default_post_format',
  'posts_per_page', 'show_on_front', 'page_on_front',
  'page_for_posts', 'default_ping_status', 'default_comment_status',
  'site_logo', 'site_icon',
];

const INTEGER_FIELDS = new Set([
  'start_of_week', 'default_category', 'posts_per_page',
  'page_on_front', 'page_for_posts', 'site_logo', 'site_icon',
]);

const BOOLEAN_FIELDS = new Set(['use_smilies']);

function isAdministrator(role: string): boolean {
  return role === 'ADMINISTRATOR';
}

function isValidEmail(value: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function isValidTimezone(tz: string): boolean {
  try {
    Intl.DateTimeFormat(undefined, { timeZone: tz });
    return true;
  } catch {
    return false;
  }
}

function buildSettingsResponse(options: { optionName: string; optionValue: string | null }[]) {
  const map = new Map(options.map((o) => [o.optionName, o.optionValue]));
  const result: Record<string, unknown> = {};
  for (const key of SETTING_KEYS) {
    const value = map.get(key);
    if (value === undefined || value === null) {
      result[key] = null;
    } else if (INTEGER_FIELDS.has(key)) {
      result[key] = parseInt(value, 10);
    } else if (BOOLEAN_FIELDS.has(key)) {
      result[key] = value === 'true' || value === '1';
    } else {
      result[key] = value;
    }
  }
  return result;
}

// ─── GET /api/settings ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const options = await prisma.option.findMany({
    where: { optionName: { in: SETTING_KEYS } },
  });

  return Response.json(buildSettingsResponse(options));
}

// ─── PATCH /api/settings ───

export async function PATCH(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const body: Record<string, unknown> = await req.json().catch(() => ({}));

  // Validate fields
  if ('email' in body) {
    const email = String(body.email ?? '');
    if (!isValidEmail(email)) return errorJson('invalid email address', 400);
  }

  if ('timezone' in body) {
    const tz = String(body.timezone ?? '');
    if (!isValidTimezone(tz)) return errorJson('invalid timezone', 400);
  }

  if ('start_of_week' in body) {
    const sow = Number(body.start_of_week);
    if (sow < 0 || sow > 6) return errorJson('start_of_week must be between 0 and 6', 400);
  }

  if ('show_on_front' in body) {
    const sof = String(body.show_on_front);
    if (sof !== 'posts' && sof !== 'page') return errorJson('show_on_front must be posts or page', 400);
  }

  if ('default_comment_status' in body) {
    const dcs = String(body.default_comment_status);
    if (dcs !== 'open' && dcs !== 'closed') return errorJson('default_comment_status must be open or closed', 400);
  }

  if ('default_ping_status' in body) {
    const dps = String(body.default_ping_status);
    if (dps !== 'open' && dps !== 'closed') return errorJson('default_ping_status must be open or closed', 400);
  }

  // Upsert each provided setting
  for (const key of SETTING_KEYS) {
    if (!(key in body)) continue;
    const value = String(body[key] ?? '');
    await prisma.option.upsert({
      where: { optionName: key },
      update: { optionValue: value },
      create: { optionName: key, optionValue: value, autoload: true },
    });
  }

  // Return full settings object
  const options = await prisma.option.findMany({
    where: { optionName: { in: SETTING_KEYS } },
  });

  return Response.json(buildSettingsResponse(options));
}
