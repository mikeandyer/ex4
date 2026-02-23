import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('外部佈景模式目錄有 {int} 筆模式', async function (this: CustomWorld, param1: number) {
  const patterns = Array.from({ length: param1 }, (_, i) => ({
    id: `pat-${i + 1}`,
    pattern_id: i + 1,
    title: `Pattern ${i + 1}`,
    content: `<!-- wp:paragraph --><p>Pattern ${i + 1}</p><!-- /wp:paragraph -->`,
    slug: `pattern-${i + 1}`,
    categories: ['featured'],
    keywords: [`pattern`, `item${i + 1}`],
    description: `Pattern ${i + 1} description`,
    viewport_width: 1200,
    block_types: ['core/paragraph'],
  }));
  this.memo.set('patternDirectory', patterns);
  this.memo.set('patterns', patterns);
});
