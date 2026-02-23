import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有已註冊公開分類法 {string}', async function (this: CustomWorld, param1: string) {
  const slug = param1;
  const taxData = {
    name: slug.charAt(0).toUpperCase() + slug.slice(1),
    slug,
    description: '',
    hierarchical: true,
    types: ['post'],
    rest_base: slug === 'category' ? 'categories' : slug === 'post_tag' ? 'tags' : slug,
    rest_namespace: 'wp/v2',
  };
  await this.prisma.option.upsert({
    where: { optionName: `registered_taxonomy_${slug}` },
    update: { optionValue: JSON.stringify(taxData) },
    create: {
      optionName: `registered_taxonomy_${slug}`,
      optionValue: JSON.stringify(taxData),
    },
  });
});
