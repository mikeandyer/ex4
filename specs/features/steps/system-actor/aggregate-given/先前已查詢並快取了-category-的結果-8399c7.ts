import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { GetAndFilterPatternsFromDirectoryService } from '../../../../../wpnext/src/services/pattern-directory-items-domain';

Given('先前已查詢並快取了 category {string} 的結果', async function (this: CustomWorld, param1: string) {
  await this.prisma.user.findFirst();
  if (!this.memo.get('patternCache')) {
    this.memo.set('patternCache', new Map());
  }
  const service = new GetAndFilterPatternsFromDirectoryService();
  service.execute({ category: param1, memo: this.memo });
});
