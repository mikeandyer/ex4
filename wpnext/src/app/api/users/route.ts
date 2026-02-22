import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

const VALID_ROLES = ['administrator', 'editor', 'author', 'contributor', 'subscriber'];

function getCapabilities(roles: string[]): Record<string, boolean> {
  const caps: Record<string, boolean> = {};
  for (const role of roles) {
    switch (role.toLowerCase()) {
      case 'administrator':
        caps['administrator'] = true;
        caps['edit_users'] = true;
        caps['list_users'] = true;
        caps['manage_options'] = true;
        caps['edit_posts'] = true;
        caps['publish_posts'] = true;
        caps['delete_posts'] = true;
        break;
      case 'editor':
        caps['editor'] = true;
        caps['edit_posts'] = true;
        caps['publish_posts'] = true;
        caps['delete_posts'] = true;
        break;
      case 'author':
        caps['author'] = true;
        caps['edit_posts'] = true;
        caps['publish_posts'] = true;
        break;
      case 'contributor':
        caps['contributor'] = true;
        caps['edit_posts'] = true;
        break;
      case 'subscriber':
        caps['subscriber'] = true;
        caps['read'] = true;
        break;
    }
  }
  return caps;
}

function getAvatarUrls(email: string) {
  const hash = Buffer.from(email.toLowerCase().trim()).toString('hex').substring(0, 32);
  return {
    '24': `https://secure.gravatar.com/avatar/${hash}?s=24`,
    '48': `https://secure.gravatar.com/avatar/${hash}?s=48`,
    '96': `https://secure.gravatar.com/avatar/${hash}?s=96`,
  };
}

function serializeUser(user: any, context = 'view') {
  const dbRoles: string[] = Array.isArray(user.roles) ? user.roles : JSON.parse(user.roles as string ?? '["SUBSCRIBER"]');
  const roles = dbRoles.map((r: string) => r.toLowerCase());

  const base = {
    id: user.id,
    name: user.displayName ?? user.username,
    url: user.url ?? '',
    description: user.description ?? '',
    link: `/author/${user.slug}`,
    slug: user.slug,
    avatar_urls: getAvatarUrls(user.email),
  };

  if (context === 'embed') {
    return {
      id: base.id,
      name: base.name,
      url: base.url,
      link: base.link,
      slug: base.slug,
      avatar_urls: base.avatar_urls,
    };
  }

  if (context === 'edit') {
    const caps = getCapabilities(roles);
    const metaObj: Record<string, unknown> = {};
    if (user.meta) {
      for (const m of user.meta) {
        metaObj[m.metaKey] = m.metaValue;
      }
    }
    return {
      ...base,
      username: user.username,
      email: user.email,
      first_name: user.firstName ?? '',
      last_name: user.lastName ?? '',
      nickname: user.nickname ?? '',
      locale: user.locale ?? '',
      registered_date: (user.registeredAt ?? user.createdAt).toISOString(),
      roles,
      capabilities: caps,
      extra_capabilities: { [roles[0]]: true },
      meta: metaObj,
    };
  }

  // view context
  return base;
}

async function generateUniqueUserSlug(base: string, excludeId?: string): Promise<string> {
  let slug = base;
  let attempt = 1;
  while (true) {
    const existing = await prisma.user.findFirst({
      where: { slug, ...(excludeId ? { id: { not: excludeId } } : {}) },
    });
    if (!existing) return slug;
    attempt++;
    slug = `${base}-${attempt}`;
  }
}

// ─── GET /api/users ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';
  const isAdmin = auth?.role === 'ADMINISTRATOR';

  // Context=edit requires admin
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isAdmin) return errorJson('permission denied', 403);
  }

  // roles filter requires admin (check both roles and roles[] formats)
  const rolesParam = searchParams.get('roles');
  const rolesArrayParam = searchParams.getAll('roles[]');
  const allRolesParams = rolesArrayParam.length > 0 ? rolesArrayParam : (rolesParam ? [rolesParam] : []);

  if (allRolesParams.length > 0) {
    if (!auth) return errorJson('permission denied', 403);
    if (!isAdmin) return errorJson('permission denied', 403);
  }

  // per_page validation
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) {
    return errorJson('per_page must not exceed 100', 400);
  }

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const offset = Number(searchParams.get('offset') ?? 0);

  const where: Prisma.UserWhereInput = {};

  // Exclude the requesting user from the list
  if (auth?.userId) {
    where.NOT = { id: auth.userId };
  }

  // Only admin sees all users; others see users with published posts
  if (!isAdmin) {
    where.posts = {
      some: { status: 'PUBLISH' },
    };
  }

  // has_published_posts filter
  const hasPublishedPosts = searchParams.get('has_published_posts');
  if (hasPublishedPosts === 'true') {
    where.posts = { some: { status: 'PUBLISH' } };
  }

  // search (name, username, email)
  const search = searchParams.get('search');
  if (search) {
    where.OR = [
      { displayName: { contains: search, mode: 'insensitive' } },
      { username: { contains: search, mode: 'insensitive' } },
      { email: { contains: search, mode: 'insensitive' } },
    ];
  }

  // roles filter - use OR semantics: users with ANY of the listed roles
  if (allRolesParams.length > 0) {
    const upperRoles = allRolesParams.map((r) => r.toUpperCase());
    const roleConditions = upperRoles.map((role) => ({
      roles: { array_contains: role },
    }));
    if (!where.AND) where.AND = [];
    (where.AND as Prisma.UserWhereInput[]).push({ OR: roleConditions });
  }

  // slug filter - supports slug=json, slug=value, and slug[]=value formats
  const slugArrayParam = searchParams.getAll('slug[]');
  const slugParam = searchParams.get('slug');
  if (slugArrayParam.length > 0) {
    where.slug = { in: slugArrayParam };
  } else if (slugParam) {
    let slugs: string[];
    try {
      slugs = JSON.parse(slugParam);
    } catch {
      slugs = slugParam.split(',').filter(Boolean);
    }
    where.slug = { in: slugs };
  }

  // include filter - supports both include=json and include[]=id format
  const includeParamSingle = searchParams.get('include');
  const includeArrayParam = searchParams.getAll('include[]');
  let includeIds: string[] | null = null;
  if (includeArrayParam.length > 0) {
    includeIds = includeArrayParam;
  } else if (includeParamSingle) {
    try {
      includeIds = JSON.parse(includeParamSingle);
    } catch {
      includeIds = includeParamSingle.split(',').filter(Boolean);
    }
  }
  if (includeIds) {
    where.id = { in: includeIds };
  }

  // exclude filter - supports both exclude=json and exclude[]=id format
  const excludeParamSingle = searchParams.get('exclude');
  const excludeArrayParam = searchParams.getAll('exclude[]');
  let excludeIds: string[] | null = null;
  if (excludeArrayParam.length > 0) {
    excludeIds = excludeArrayParam;
  } else if (excludeParamSingle) {
    try {
      excludeIds = JSON.parse(excludeParamSingle);
    } catch {
      excludeIds = excludeParamSingle.split(',').filter(Boolean);
    }
  }
  if (excludeIds) {
    if (includeIds) {
      where.id = { in: includeIds.filter((id) => !excludeIds!.includes(id)) };
    } else {
      where.id = { notIn: excludeIds };
    }
  }

  // Sorting
  const orderbyParam = searchParams.get('orderby') ?? 'name';
  const orderParam = (searchParams.get('order') ?? 'asc') as 'asc' | 'desc';

  let orderBy: Prisma.UserOrderByWithRelationInput | undefined;
  switch (orderbyParam) {
    case 'name':
      orderBy = { displayName: orderParam };
      break;
    case 'id':
      // Use createdAt for stable ordering (UUIDs are random)
      orderBy = { createdAt: orderParam };
      break;
    case 'registered_date':
      orderBy = { registeredAt: orderParam };
      break;
    case 'slug':
      orderBy = { slug: orderParam };
      break;
    case 'include':
      orderBy = undefined;
      break;
    default:
      orderBy = { displayName: orderParam };
  }

  const total = await prisma.user.count({ where });

  const users = await prisma.user.findMany({
    where,
    include: { meta: true },
    ...(orderBy ? { orderBy } : {}),
    skip: (page - 1) * perPage + offset,
    take: perPage,
  });

  // Handle orderby=include
  let serialized: ReturnType<typeof serializeUser>[];
  if (orderbyParam === 'include' && includeIds) {
    const usersMap = new Map(users.map((u) => [u.id, u]));
    const ordered = includeIds.map((id) => usersMap.get(id)).filter(Boolean);
    serialized = ordered.map((u) => serializeUser(u!, context));
  } else {
    serialized = users.map((u) => serializeUser(u, context));
  }

  const totalPages = Math.ceil(total / perPage);

  return Response.json({
    items: serialized,
    total,
    total_pages: totalPages,
    page,
    per_page: perPage,
  });
}

// ─── POST /api/users ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const body = await req.json();

  // Required fields
  if (!body.username || body.username.trim() === '') {
    return errorJson('username is required', 400);
  }
  if (!body.email || body.email.trim() === '') {
    return errorJson('email is required', 400);
  }
  if (!body.password || body.password.trim() === '') {
    return errorJson('password is required', 400);
  }

  // Email format validation
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailRegex.test(body.email)) {
    return errorJson('invalid email format', 400);
  }

  // Role validation - accept both string and array formats
  let roles: string[] = ['SUBSCRIBER'];
  const rolesInput = body.roles
    ? (Array.isArray(body.roles) ? body.roles : [body.roles])
    : [];
  if (rolesInput.length > 0) {
    for (const role of rolesInput) {
      if (!VALID_ROLES.includes(String(role).toLowerCase())) {
        return errorJson('invalid role', 400);
      }
    }
    roles = rolesInput.map((r: string) => String(r).toUpperCase());
  }

  // Uniqueness check
  const existingByUsername = await prisma.user.findUnique({ where: { username: body.username } });
  if (existingByUsername) return errorJson('username already exists', 400);

  const existingByEmail = await prisma.user.findUnique({ where: { email: body.email } });
  if (existingByEmail) return errorJson('email already exists', 400);

  // Slug generation
  const baseSlug = body.slug
    ? body.slug.toLowerCase()
    : body.username.toLowerCase().replace(/_/g, '-').replace(/\s+/g, '-');
  const slug = await generateUniqueUserSlug(baseSlug);

  // Create user
  const user = await prisma.user.create({
    data: {
      username: body.username,
      email: body.email,
      slug,
      displayName: body.name ?? body.username,
      passwordHash: `hashed_${body.password}`,
      roles,
      firstName: body.first_name ?? '',
      lastName: body.last_name ?? '',
      nickname: body.nickname ?? '',
      url: body.url ?? '',
      description: body.description ?? '',
      locale: body.locale ?? '',
    },
  });

  // Handle meta
  if (body.meta && typeof body.meta === 'object') {
    for (const [key, value] of Object.entries(body.meta)) {
      await prisma.userMeta.upsert({
        where: { userId_metaKey: { userId: user.id, metaKey: key } },
        update: { metaValue: String(value) },
        create: { userId: user.id, metaKey: key, metaValue: String(value) },
      });
    }
  }

  const meta = await prisma.userMeta.findMany({ where: { userId: user.id } });
  const userWithMeta = { ...user, meta };

  return Response.json(serializeUser(userWithMeta, 'edit'), { status: 201 });
}
