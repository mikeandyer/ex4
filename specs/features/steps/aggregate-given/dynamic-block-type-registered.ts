import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const dynamicBlockDefaults: Record<string, { title: string; attributes?: Record<string, unknown> }> = {
  'core/latest-posts': {
    title: 'Latest Posts',
    attributes: { postsToShow: { type: 'number', default: 5 }, displayPostDate: { type: 'boolean', default: false } },
  },
  'core/archives': {
    title: 'Archives',
    attributes: { displayAsDropdown: { type: 'boolean', default: false }, showPostCounts: { type: 'boolean', default: false } },
  },
  'core/categories': {
    title: 'Categories',
    attributes: { displayAsDropdown: { type: 'boolean', default: false }, showHierarchy: { type: 'boolean', default: false } },
  },
  'core/search': { title: 'Search' },
  'core/tag-cloud': { title: 'Tag Cloud' },
  'core/calendar': { title: 'Calendar' },
  'core/rss': {
    title: 'RSS',
    attributes: { feedURL: { type: 'string' }, itemsToShow: { type: 'number', default: 5 } },
  },
};

Given('系統中已註冊動態區塊 {string}', async function (this: CustomWorld, blockName: string) {
  const defaults = dynamicBlockDefaults[blockName] ?? { title: blockName };

  await this.prisma.blockType.upsert({
    where: { name: blockName },
    update: { isDynamic: true },
    create: {
      name: blockName,
      title: defaults.title,
      isDynamic: true,
      attributes: defaults.attributes ?? {},
      providesContext: {},
      usesContext: [],
      supports: {},
      keywords: [],
      styles: [],
      variations: [],
      editorScriptHandles: [],
      scriptHandles: [],
      viewScriptHandles: [],
      editorStyleHandles: [],
      styleHandles: [],
    },
  });
});
