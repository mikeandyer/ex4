import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

const POST_FORMATS = [
  'standard', 'aside', 'chat', 'gallery', 'link',
  'image', 'quote', 'status', 'video', 'audio',
];

// ─── GET /api/search ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;

  const search = searchParams.get('search');
  if (!search) return errorJson('search parameter is required', 400);

  const type = searchParams.get('type') ?? 'post';
  const subtype = searchParams.get('subtype');
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);

  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const includeIds = searchParams.getAll('include[]');
  const excludeIds = searchParams.getAll('exclude[]');

  const skip = (page - 1) * perPage;

  if (type === 'post') {
    const postTypes: Prisma.EnumPostTypeFilter['in'] = [];
    if (!subtype || subtype === 'any') {
      postTypes.push('POST', 'PAGE');
    } else if (subtype === 'post') {
      postTypes.push('POST');
    } else if (subtype === 'page') {
      postTypes.push('PAGE');
    } else {
      postTypes.push('POST');
    }

    const where: Prisma.PostWhereInput = {
      status: 'PUBLISH',
      type: { in: postTypes },
      title: { contains: search, mode: 'insensitive' },
    };

    if (includeIds.length > 0) where.id = { in: includeIds };
    if (excludeIds.length > 0) where.id = { notIn: excludeIds };

    const total = await prisma.post.count({ where });
    const posts = await prisma.post.findMany({
      where,
      skip,
      take: perPage,
      orderBy: { publishedAt: { sort: 'desc', nulls: 'last' } },
    });

    const items = posts.map((p) => ({
      id: p.id,
      title: p.title,
      url: `/posts/${p.slug}`,
      type: 'post',
      subtype: p.type === 'PAGE' ? 'page' : 'post',
    }));

    return Response.json({
      items,
      total,
      total_pages: Math.ceil(total / perPage) || 0,
    });
  }

  if (type === 'term') {
    const taxonomies: Prisma.EnumTaxonomyTypeFilter['in'] = [];
    if (!subtype || subtype === 'any') {
      taxonomies.push('CATEGORY', 'TAG');
    } else if (subtype === 'category') {
      taxonomies.push('CATEGORY');
    } else if (subtype === 'post_tag') {
      taxonomies.push('TAG');
    } else {
      taxonomies.push('CATEGORY', 'TAG');
    }

    const where: Prisma.TermWhereInput = {
      taxonomy: { in: taxonomies },
      name: { contains: search, mode: 'insensitive' },
    };

    const total = await prisma.term.count({ where });
    const terms = await prisma.term.findMany({
      where,
      skip,
      take: perPage,
      orderBy: { name: 'asc' },
    });

    const items = terms.map((t) => ({
      id: t.id,
      title: t.name,
      url: t.taxonomy === 'CATEGORY' ? `/category/${t.slug}` : `/tag/${t.slug}`,
      type: 'term',
      subtype: t.taxonomy === 'CATEGORY' ? 'category' : 'post_tag',
    }));

    return Response.json({
      items,
      total,
      total_pages: Math.ceil(total / perPage) || 0,
    });
  }

  if (type === 'post-format') {
    const matching = POST_FORMATS.filter((f) =>
      f.toLowerCase().includes(search.toLowerCase()),
    );
    const items = matching.map((f) => ({
      id: f,
      title: f.charAt(0).toUpperCase() + f.slice(1),
      url: `/?post_format=${f}`,
      type: 'post-format',
      subtype: 'post_format',
    }));
    return Response.json({
      items,
      total: items.length,
      total_pages: 1,
    });
  }

  // Unknown type: return empty
  return Response.json({ items: [], total: 0, total_pages: 0 });
}
