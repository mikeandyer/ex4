import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';
import { parsePageParams } from '../helpers/parse-params';

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT',
  publish: 'PUBLISH',
  future: 'FUTURE',
  pending: 'PENDING',
  private: 'PRIVATE',
  trash: 'TRASH',
};

Given(
  /^系統中有頁面 "([^"]+)"，作者 "([^"]+)"(?:，(.*))?$/,
  async function (this: CustomWorld, pageIdRef: string, authorName: string, paramsStr?: string) {
    const authorId = this.ids.get(authorName) ?? authorName;
    const attrs = parsePageParams(paramsStr ?? '');

    const status = (attrs.status ? STATUS_MAP[String(attrs.status).toLowerCase()] : null) ?? 'DRAFT';
    const title = attrs.title != null ? String(attrs.title) : 'Untitled';
    const slug = attrs.slug != null ? String(attrs.slug) : `page-${pageIdRef}`.toLowerCase().replace(/[^a-z0-9-]/g, '-');
    const content = attrs.content != null ? String(attrs.content) : '';
    const parentRef = attrs.parent;
    const parentId = parentRef != null ? (this.ids.get(String(parentRef)) ?? String(parentRef)) : null;

    const explicitId = postRefToUuid(pageIdRef);

    const page = await this.prisma.post.upsert({
      where: { id: explicitId },
      update: {
        authorId,
        status: status as any,
        title,
        slug,
        content,
        parentId,
      },
      create: {
        id: explicitId,
        authorId,
        title,
        slug,
        status: status as any,
        type: 'PAGE',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
        content,
        parentId,
      },
    });

    this.ids.set(pageIdRef, page.id);
  },
);
