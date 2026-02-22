import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { parsePostParams } from '../helpers/parse-params';

When(
  /^系統驗證建立文章權限，(.*)$/,
  async function (this: CustomWorld, paramsStr: string) {
    const params = parsePostParams(paramsStr);

    const requesterIdRaw = params.requesterId ?? params.requester_id;
    const requesterId = requesterIdRaw != null ? (this.ids.get(String(requesterIdRaw)) ?? String(requesterIdRaw)) : undefined;
    const requesterRole = (params.requesterRole ?? params.requester_role) != null ? String(params.requesterRole ?? params.requester_role) : '';
    const status = params.status != null ? String(params.status) : undefined;
    const sticky = params.sticky === true;
    const authorId = params.authorId ?? params.author_id;
    const authorIdResolved = authorId != null ? (this.ids.get(String(authorId)) ?? String(authorId)) : undefined;
    const categories = Array.isArray(params.categories) ? params.categories.map((r) => this.ids.get(r) ?? r) : undefined;

    const service = this.services.checkCreatePermissions as { execute(cmd: unknown): Promise<unknown> };

    try {
      const result = await service.execute({
        userId: requesterId,
        role: requesterRole,
        status,
        sticky,
        authorName: authorIdResolved,
        categoryIds: categories,
      });
      this.lastResult = result;
      this.lastError = null;
    } catch (error) {
      if (error instanceof Error && error.message === 'Not yet implemented') {
        throw error;
      }
      this.lastError = error instanceof Error ? error : new Error(String(error));
      this.lastResult = null;
    }
  },
);
