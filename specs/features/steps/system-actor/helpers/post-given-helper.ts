import { parsePostParams } from './parse-params';

export const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT',
  publish: 'PUBLISH',
  future: 'FUTURE',
  pending: 'PENDING',
  private: 'PRIVATE',
  trash: 'TRASH',
};

const FORMAT_MAP: Record<string, string> = {
  standard: 'STANDARD',
  aside: 'ASIDE',
  chat: 'CHAT',
  gallery: 'GALLERY',
  link: 'LINK',
  image: 'IMAGE',
  quote: 'QUOTE',
  status: 'STATUS',
  video: 'VIDEO',
  audio: 'AUDIO',
};

export function postRefToUuid(ref: string): string {
  const match = String(ref).match(/(\d+)$/);
  if (match) {
    const num = parseInt(match[1], 10);
    return `00000000-0000-0000-0002-${String(num).padStart(12, '0')}`;
  }
  return ref;
}

/** Attachments use segment 0003 to avoid collision with posts (0002) */
export function attachmentRefToUuid(ref: string): string {
  const match = ref.match(/(\d+)$/);
  if (match) {
    const num = parseInt(match[1], 10);
    return `00000000-0000-0000-0003-${String(num).padStart(12, '0')}`;
  }
  return ref;
}

/** Comments use segment 0004 */
export function commentRefToUuid(ref: string): string {
  if (/^[0-9a-f-]{36}$/i.test(ref)) return ref;
  const match = ref.match(/(\d+)$/);
  if (match) {
    const num = parseInt(match[1], 10);
    return `00000000-0000-0000-0004-${String(num).padStart(12, '0')}`;
  }
  return crypto.randomUUID();
}

/** Terms: CATEGORY=0005, TAG=0006, NAV_MENU=0007 */
export function termRefToUuid(ref: string, segment: 5 | 6 | 7 = 6): string {
  const match = String(ref).match(/(\d+)$/);
  if (match) {
    const num = parseInt(match[1], 10);
    return `00000000-0000-0000-000${segment}-${String(num).padStart(12, '0')}`;
  }
  return ref;
}

/** Revisions use segment 0008 to avoid collision with posts (0002) */
export function revisionRefToUuid(ref: string): string {
  const match = String(ref).match(/(\d+)$/);
  if (match) {
    const num = parseInt(match[1], 10);
    return `00000000-0000-0000-0008-${String(num).padStart(12, '0')}`;
  }
  return crypto.randomUUID();
}

export interface PostAttrs {
  status?: string;
  format?: string;
  title?: string;
  content?: string;
  excerpt?: string;
  slug?: string;
  previousStatus?: string;
  categories?: string[];
  password?: string | null;
  sticky?: boolean;
  featuredMedia?: string;
  meta?: Record<string, string>;
  modified?: string;
  hasContent?: boolean;
  comment_count?: number;
}

export function parsePostAttrs(attrsStr: string | undefined): PostAttrs {
  if (!attrsStr || attrsStr.trim() === '') return {};

  const params = parsePostParams(attrsStr);
  const result: PostAttrs = {};

  if (params.status != null) result.status = String(params.status);
  if (params.format != null) result.format = String(params.format);
  if (params.title != null) result.title = String(params.title);
  if (params.content != null) result.content = String(params.content);
  if (params.excerpt != null) result.excerpt = String(params.excerpt);
  if (params.slug != null) result.slug = String(params.slug);
  if (params.previousStatus != null) result.previousStatus = String(params.previousStatus);
  if (Array.isArray(params.categories)) result.categories = params.categories;
  if (params.sticky === true || params.sticky === false) result.sticky = params.sticky;
  if (params.featured_media != null) result.featuredMedia = String(params.featured_media);
  if (params.modified != null) result.modified = String(params.modified);
  if (params.comment_count != null) result.comment_count = Number(params.comment_count);
  if (attrsStr.includes('無密碼')) result.password = null;
  else if (params.password != null) result.password = String(params.password);
  if (attrsStr.includes('含 content')) result.hasContent = true;

  const metaMatch = attrsStr.match(/meta\s*\{([^}]+)\}/);
  if (metaMatch) {
    try {
      result.meta = JSON.parse(`{${metaMatch[1]}}`) as Record<string, string>;
    } catch {
      result.meta = {};
    }
  }

  return result;
}

export function toPrismaPostData(
  authorId: string,
  attrs: PostAttrs,
  ids: Map<string, string>,
): Record<string, unknown> {
  const status = (attrs.status ? STATUS_MAP[attrs.status.toLowerCase()] : null) ?? 'DRAFT';
  const format = (attrs.format ? FORMAT_MAP[attrs.format.toLowerCase()] : null) ?? 'STANDARD';

  const data: Record<string, unknown> = {
    authorId,
    title: attrs.title ?? 'Untitled',
    slug: attrs.slug ?? 'untitled',
    content: attrs.content ?? (attrs.hasContent ? 'Some content' : ''),
    excerpt: attrs.excerpt ?? '',
    status,
    type: 'POST',
    format,
    commentStatus: 'OPEN',
    pingStatus: 'OPEN',
    sticky: attrs.sticky ?? false,
    password: attrs.password ?? null,
    featuredMediaId: null,
  };

  if (attrs.featuredMedia) {
    data.featuredMediaId = ids.get(attrs.featuredMedia) ?? attrs.featuredMedia;
  }

  if (attrs.modified) {
    const d = new Date(attrs.modified);
    data.updatedAt = d;
    data.updatedAtGmt = d;
  }

  return data;
}
