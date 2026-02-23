export interface PatternItem {
  id: string | number;
  pattern_id?: string | number;
  title: string;
  content?: string;
  slug?: string;
  categories?: string | string[];
  keywords?: string | string[];
  description?: string;
  viewport_width?: number;
  block_types?: string | string[];
}

export interface GetAndFilterPatternsFromDirectoryCommand {
  category?: string;
  keyword?: string;
  slug?: string | string[];
  memo?: Map<string, unknown>;
}

export interface GetAndFilterPatternsFromDirectoryResult {
  items: PatternItem[];
}

function toArray(v: string | string[] | undefined): string[] {
  if (v === undefined || v === null) return [];
  return Array.isArray(v) ? v : [v];
}

function normalizeCategories(c: string | string[] | undefined): string[] {
  const arr = toArray(c);
  return arr.flatMap((s) => s.split(/[,\s]+/).map((x) => x.trim()).filter(Boolean));
}

function normalizeKeywords(k: string | string[] | undefined): string[] {
  const arr = toArray(k);
  return arr.flatMap((s) => s.split(/[,\s]+/).map((x) => x.trim()).filter(Boolean));
}

function toFullPattern(raw: Record<string, unknown>, index: number): PatternItem {
  const id = raw.id ?? raw.key ?? `pat-${index}`;
  const patternId = raw.pattern_id ?? raw.id ?? id;
  const categories = raw.categories;
  const keywords = raw.keywords;
  const blockTypes = raw.block_types;
  const slug = raw.slug !== undefined ? String(raw.slug) : undefined;

  return {
    id,
    pattern_id: patternId,
    title: String(raw.title ?? ''),
    content: raw.content !== undefined ? String(raw.content) : '',
    slug,
    categories: Array.isArray(categories) ? categories : categories !== undefined ? [String(categories)] : [],
    keywords: Array.isArray(keywords) ? keywords : keywords !== undefined ? [String(keywords)] : [],
    description: raw.description !== undefined ? String(raw.description) : undefined,
    viewport_width: raw.viewport_width !== undefined ? Number(raw.viewport_width) : undefined,
    block_types: Array.isArray(blockTypes) ? blockTypes : blockTypes !== undefined ? [String(blockTypes)] : [],
  };
}

function cacheKey(category?: string, keyword?: string, slug?: string | string[]): string {
  const parts: string[] = [];
  if (category !== undefined) parts.push(`category:${category}`);
  if (keyword !== undefined) parts.push(`keyword:${keyword}`);
  if (slug !== undefined) {
    const s = Array.isArray(slug) ? slug.join(',') : slug;
    parts.push(`slug:${s}`);
  }
  return parts.join('|');
}

export class GetAndFilterPatternsFromDirectoryService {
  constructor(_prisma?: unknown) {}

  execute(cmd: GetAndFilterPatternsFromDirectoryCommand): GetAndFilterPatternsFromDirectoryResult {
    const memo = cmd.memo ?? new Map<string, unknown>();
    const rawPatterns =
      (memo.get('patternDirectory') as PatternItem[] | Record<string, unknown>[] | undefined) ??
      (memo.get('patterns') as PatternItem[] | Record<string, unknown>[] | undefined) ??
      [];

    const patterns: PatternItem[] = Array.isArray(rawPatterns)
      ? rawPatterns.map((p, i) => (typeof p === 'object' && p !== null ? toFullPattern(p as Record<string, unknown>, i) : p as PatternItem))
      : [];

    const { category, keyword, slug } = cmd;

    // Check cache when category/keyword/slug match
    const cache = memo.get('patternCache') as Map<string, PatternItem[]> | undefined;
    if (cache) {
      const key = cacheKey(category, keyword, slug);
      const cached = cache.get(key);
      if (cached) {
        memo.set('fromCache', true);
        return { items: cached };
      }
    }

    memo.set('fromCache', false);

    let filtered = patterns;

    if (category !== undefined && category !== '') {
      const catLower = category.toLowerCase();
      filtered = filtered.filter((p) => {
        const cats = normalizeCategories(p.categories);
        return cats.some((c) => c.toLowerCase() === catLower);
      });
    }

    if (keyword !== undefined && keyword !== '') {
      const kwLower = keyword.toLowerCase();
      filtered = filtered.filter((p) => {
        const kws = normalizeKeywords(p.keywords);
        return kws.some((k) => k.toLowerCase() === kwLower);
      });
    }

    if (slug !== undefined) {
      const slugs = Array.isArray(slug) ? slug : [slug];
      const slugSet = new Set(slugs.map((s) => String(s).toLowerCase()));
      filtered = filtered.filter((p) => {
        const pSlug = p.slug ?? (p as Record<string, unknown>).name;
        const s = pSlug !== undefined ? String(pSlug).toLowerCase() : '';
        return s && slugSet.has(s);
      });
    }

    // Store in cache for future hits
    if (cache) {
      const key = cacheKey(category, keyword, slug);
      cache.set(key, filtered);
    }

    return { items: filtered };
  }
}
