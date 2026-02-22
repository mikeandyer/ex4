import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 佈景模式目錄中有 {int} 筆佈景模式', async function (this: CustomWorld, count: number) {
  const items = Array.from({ length: count }, (_, i) => ({
    id: `PAT-${String(i + 1).padStart(3, '0')}`,
    title: `Pattern ${i + 1}`,
    slug: `pattern-${i + 1}`,
    content: `<!-- wp:paragraph --><p>Pattern ${i + 1}</p><!-- /wp:paragraph -->`,
    categories: 'featured',
    keywords: `pattern,item${i + 1}`,
    description: `Pattern ${i + 1} description`,
    viewport_width: 1200,
    block_types: 'core/paragraph',
    pattern_id: i + 1,
  }));
  this.memo.set('pattern_directory_items', items);
  // Store in Option table so the API route can serve it (fake adapter).
  await this.prisma.option.upsert({
    where: { optionName: 'pattern_directory_items_data' },
    update: { optionValue: JSON.stringify(items) },
    create: {
      optionName: 'pattern_directory_items_data',
      optionValue: JSON.stringify(items),
      autoload: false,
    },
  });
});
