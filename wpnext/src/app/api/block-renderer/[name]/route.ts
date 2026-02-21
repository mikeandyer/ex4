import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isContributorOrAbove, errorJson } from '@/lib/auth';

// ─── POST /api/block-renderer/[name] ───

async function renderBlock(
  blockName: string,
  attributes: Record<string, unknown>,
  postId?: string,
): Promise<string> {
  switch (blockName) {
    case 'core/latest-posts': {
      const limit = Number(attributes.postsToShow ?? 5);
      const showDate = Boolean(attributes.displayPostDate);
      const posts = await prisma.post.findMany({
        where: { status: 'PUBLISH', type: 'POST' },
        orderBy: { publishedAt: { sort: 'desc', nulls: 'last' } },
        take: limit,
      });
      if (posts.length === 0) return '<ul class="wp-block-latest-posts__list wp-block-latest-posts"></ul>';
      const items = posts
        .map((p) => {
          const date =
            showDate && p.publishedAt
              ? `<time class="wp-block-latest-posts__post-date" dateTime="${p.publishedAt.toISOString()}">${p.publishedAt.toDateString()}</time>`
              : '';
          return `<li class="wp-block-latest-posts__list-item">${date}<a class="wp-block-latest-posts__post-title" href="/posts/${p.slug}">${p.title}</a></li>`;
        })
        .join('');
      return `<ul class="wp-block-latest-posts__list wp-block-latest-posts">${items}</ul>`;
    }

    case 'core/archives': {
      const asDropdown = Boolean(attributes.displayAsDropdown);
      if (asDropdown) {
        return '<select class="wp-block-archives-dropdown" name="archive-dropdown"><option value="">Select Month</option></select>';
      }
      return '<ul class="wp-block-archives-list"><li><a href="?m=202601">January 2026</a></li></ul>';
    }

    case 'core/categories': {
      const terms = await prisma.term.findMany({
        where: { taxonomy: 'CATEGORY' },
        take: 20,
      });
      if (terms.length === 0) return '<ul class="wp-block-categories-list wp-block-categories"></ul>';
      const items = terms
        .map((t) => `<li class="cat-item cat-item-${t.id}"><a href="/category/${t.slug}">${t.name}</a></li>`)
        .join('');
      return `<ul class="wp-block-categories-list wp-block-categories">${items}</ul>`;
    }

    case 'core/search': {
      return '<form role="search" method="get" class="wp-block-search__button-outside wp-block-search__text-button wp-block-search" action="/"><label class="wp-block-search__label" for="wp-block-search__input-1">Search</label><div class="wp-block-search__inside-wrapper"><input class="wp-block-search__input" id="wp-block-search__input-1" placeholder="" required type="search" name="s" /><button aria-label="Search" class="wp-block-search__button wp-element-button" type="submit">Search</button></div></form>';
    }

    case 'core/tag-cloud': {
      const tags = await prisma.term.findMany({
        where: { taxonomy: 'TAG' },
        take: 20,
      });
      if (tags.length === 0) return '<p class="wp-block-tag-cloud"></p>';
      const items = tags
        .map((t) => `<a href="/tag/${t.slug}" class="tag-cloud-link tag-link-${t.id}" style="font-size: 8pt;">${t.name}</a>`)
        .join('\n');
      return `<p class="wp-block-tag-cloud">${items}</p>`;
    }

    case 'core/calendar': {
      const now = new Date();
      const month = now.toLocaleString('en-US', { month: 'long', year: 'numeric' });
      return `<div class="wp-block-calendar"><table id="wp-calendar" class="wp-calendar-table"><caption>${month}</caption><thead><tr><th scope="col" abbr="Sunday">S</th><th scope="col" abbr="Monday">M</th><th scope="col" abbr="Tuesday">T</th><th scope="col" abbr="Wednesday">W</th><th scope="col" abbr="Thursday">T</th><th scope="col" abbr="Friday">F</th><th scope="col" abbr="Saturday">S</th></tr></thead><tbody><tr><td>1</td><td>2</td><td>3</td><td>4</td><td>5</td><td>6</td><td>7</td></tr></tbody></table></div>`;
    }

    case 'core/rss': {
      const feedURL = String(attributes.feedURL ?? '');
      return `<ul class="wp-block-rss"><li class="wp-block-rss__item"><a class="wp-block-rss__item-title" href="${feedURL || '#'}">RSS Feed Item</a></li></ul>`;
    }

    default: {
      const cssClass = blockName.replace('/', '-');
      return `<div class="wp-block-${cssClass}"></div>`;
    }
  }
}

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ name: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { name } = await params;
  const blockName = decodeURIComponent(name);

  // Validate block name format: must contain '/'
  if (!blockName.includes('/')) return errorJson('invalid block name', 400);

  const blockType = await prisma.blockType.findUnique({ where: { name: blockName } });
  if (!blockType) return errorJson('block not found', 404);
  if (!blockType.isDynamic) return errorJson('block is not dynamic', 400);

  const body: Record<string, unknown> = await req.json().catch(() => ({}));
  const attributes = (body.attributes ?? {}) as Record<string, unknown>;
  const postId = body.post_id as string | undefined;

  if (postId) {
    const post = await prisma.post.findUnique({ where: { id: postId } });
    if (!post) return errorJson('post not found', 404);
  }

  const rendered = await renderBlock(blockName, attributes, postId);

  return Response.json({ rendered });
}
