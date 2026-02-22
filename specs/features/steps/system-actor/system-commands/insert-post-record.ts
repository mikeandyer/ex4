import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統建立文章記錄，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePostParams(paramsStr);

    const title = params.title != null ? String(params.title) : 'Untitled';
    const authorRef = params.author ?? params.requesterId;
    const authorId = authorRef ? (this.ids.get(String(authorRef)) ?? String(authorRef)) : (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No author');

    const service = this.services.insertPostRecord as { execute(cmd: unknown): Promise<{ id: string }> };

    try {
      const result = await service.execute({
        postId: '',
        title,
        authorId,
        status: params.status != null ? String(params.status) : undefined,
        format: params.format != null ? String(params.format) : undefined,
        password: params.password != null ? String(params.password) : undefined,
        sticky: params.sticky === true,
        date: params.date != null ? String(params.date) : undefined,
        content: params.content != null ? String(params.content) : undefined,
        excerpt: params.excerpt != null ? String(params.excerpt) : undefined,
        commentStatus: params.comment_status != null ? String(params.comment_status) : undefined,
        pingStatus: params.ping_status != null ? String(params.ping_status) : undefined,
      });
      this.lastResult = result;
      this.lastError = null;
      this.memo.set('lastPostId', result.id);
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
