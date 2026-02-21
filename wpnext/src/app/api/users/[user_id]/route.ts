import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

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

  const caps = getCapabilities(roles);
  const metaObj: Record<string, unknown> = {};
  if (user.meta) {
    for (const m of user.meta) {
      metaObj[m.metaKey] = m.metaValue;
    }
  }

  if (context === 'edit') {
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

type Params = { params: Promise<{ user_id: string }> };

// ─── GET /api/users/[user_id] ───

export async function GET(req: NextRequest, { params }: Params) {
  const { user_id } = await params;
  const auth = verifyToken(req);
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  // Context=edit on another user requires admin
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    // Allow if admin or looking at self (but self should use /me)
    if (auth.role !== 'ADMINISTRATOR') {
      // Check if looking at self
      if (auth.userId !== user_id) {
        return errorJson('permission denied', 403);
      }
    }
  }

  const user = await prisma.user.findUnique({
    where: { id: user_id },
    include: { meta: true },
  });

  if (!user) return errorJson('user not found', 404);

  const isAdmin = auth?.role === 'ADMINISTRATOR';
  const isSelf = auth?.userId === user_id;

  // Check if user has published posts (needed for non-admin access)
  if (!isAdmin && !isSelf) {
    const publishedPost = await prisma.post.findFirst({
      where: { authorId: user.id, status: 'PUBLISH' },
    });
    if (!publishedPost) return errorJson('user not found', 404);
  }

  return Response.json(serializeUser(user, context));
}

// ─── PUT /api/users/[user_id] ───

export async function PUT(req: NextRequest, { params }: Params) {
  const { user_id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const isAdmin = auth.role === 'ADMINISTRATOR';
  const isSelf = auth.userId === user_id;

  // Must be admin or self to update
  if (!isAdmin && !isSelf) return errorJson('permission denied', 403);

  const user = await prisma.user.findUnique({
    where: { id: user_id },
    include: { meta: true },
  });
  if (!user) return errorJson('user not found', 404);

  const body = await req.json();

  // Cannot change username
  if (body.username !== undefined && body.username !== user.username) {
    return errorJson('username cannot be changed', 400);
  }

  // Role change requires admin
  if (body.roles !== undefined && !isAdmin) {
    return errorJson('permission denied', 403);
  }

  // Validate roles
  if (body.roles && Array.isArray(body.roles)) {
    for (const role of body.roles) {
      if (!VALID_ROLES.includes(role.toLowerCase())) {
        return errorJson('invalid role', 400);
      }
    }
  }

  // Email uniqueness
  if (body.email && body.email !== user.email) {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(body.email)) return errorJson('invalid email format', 400);
    const existing = await prisma.user.findFirst({
      where: { email: body.email, id: { not: user_id } },
    });
    if (existing) return errorJson('email already exists', 400);
  }

  const updateData: any = {};
  if (body.name !== undefined) updateData.displayName = body.name;
  if (body.first_name !== undefined) updateData.firstName = body.first_name;
  if (body.last_name !== undefined) updateData.lastName = body.last_name;
  if (body.email !== undefined) updateData.email = body.email;
  if (body.url !== undefined) updateData.url = body.url;
  if (body.description !== undefined) updateData.description = body.description;
  if (body.nickname !== undefined) updateData.nickname = body.nickname;
  if (body.slug !== undefined) updateData.slug = body.slug;
  if (body.locale !== undefined) updateData.locale = body.locale;
  if (body.password !== undefined) updateData.passwordHash = `hashed_${body.password}`;
  if (body.roles !== undefined) updateData.roles = body.roles.map((r: string) => r.toUpperCase());

  const updated = await prisma.user.update({
    where: { id: user_id },
    data: updateData,
    include: { meta: true },
  });

  // Handle meta
  if (body.meta && typeof body.meta === 'object') {
    for (const [key, value] of Object.entries(body.meta)) {
      await prisma.userMeta.upsert({
        where: { userId_metaKey: { userId: user_id, metaKey: key } },
        update: { metaValue: String(value) },
        create: { userId: user_id, metaKey: key, metaValue: String(value) },
      });
    }
    const meta = await prisma.userMeta.findMany({ where: { userId: user_id } });
    return Response.json(serializeUser({ ...updated, meta }, 'edit'));
  }

  return Response.json(serializeUser(updated, 'edit'));
}

// ─── DELETE /api/users/[user_id] ───

export async function DELETE(req: NextRequest, { params }: Params) {
  const { user_id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');
  if (force !== 'true') return errorJson('force is required to delete a user', 400);

  const reassignParam = searchParams.get('reassign');
  if (!reassignParam) return errorJson('reassign is required', 400);

  // Cannot delete self
  if (auth.userId === user_id) return errorJson('cannot delete self', 400);

  // Find user to delete
  const user = await prisma.user.findUnique({
    where: { id: user_id },
    include: { meta: true },
  });
  if (!user) return errorJson('user not found', 404);

  // Find reassign user
  const reassignUser = await prisma.user.findUnique({ where: { id: reassignParam } });
  if (!reassignUser) return errorJson('reassign user not found', 404);

  // Serialize before deletion (for response)
  const previous = serializeUser(user, 'edit');

  // Reassign posts
  await prisma.post.updateMany({
    where: { authorId: user_id },
    data: { authorId: reassignParam },
  });

  // Delete user (meta cascades)
  await prisma.user.delete({ where: { id: user_id } });

  return Response.json({ deleted: true, previous });
}
