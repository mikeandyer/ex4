import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * 區塊類型的預設屬性，依 name 對應不同的 attributes / supports / variations / keywords。
 * 這裡模擬 WordPress 核心區塊的結構。
 */
const defaultBlockData: Record<string, { attributes?: Record<string, unknown>; supports?: Record<string, unknown>; variations?: unknown[]; keywords?: string[] }> = {
  'core/paragraph': {
    attributes: { content: { type: 'string' }, dropCap: { type: 'boolean' } },
    supports: { color: true, typography: true },
    keywords: ['text', 'paragraph'],
  },
  'core/heading': {
    attributes: { content: { type: 'string' }, level: { type: 'number', default: 2 } },
    supports: { color: true, typography: true, anchor: true },
    keywords: ['title', 'heading'],
  },
  'core/image': {
    attributes: { url: { type: 'string' }, alt: { type: 'string' }, caption: { type: 'string' } },
    supports: { align: true },
    keywords: ['img', 'photo', 'picture'],
  },
  'core/button': {
    attributes: { text: { type: 'string' }, url: { type: 'string' } },
    supports: { color: true, typography: true },
    keywords: ['link'],
  },
  'core/columns': {
    attributes: { verticalAlignment: { type: 'string' } },
    supports: { align: true, color: true },
    keywords: ['columns', 'grid'],
  },
  'core/column': {
    attributes: { verticalAlignment: { type: 'string' }, width: { type: 'string' } },
    supports: { color: true },
    keywords: ['column'],
  },
  'core/embed': {
    attributes: { url: { type: 'string' }, type: { type: 'string' } },
    supports: { align: true },
    variations: [
      { name: 'youtube', title: 'YouTube' },
      { name: 'twitter', title: 'Twitter' },
      { name: 'vimeo', title: 'Vimeo' },
    ],
    keywords: ['embed', 'video'],
  },
  'core/latest-posts': {
    attributes: { postsToShow: { type: 'number', default: 5 } },
    supports: { align: true },
    keywords: ['recent', 'posts'],
  },
  'core/archives': {
    attributes: { showPostCounts: { type: 'boolean' } },
    supports: { align: true },
    keywords: ['archive'],
  },
};

Given('系統中有以下區塊類型：', async function (this: CustomWorld, dataTable: DataTable) {
  const rows = dataTable.hashes();

  for (const row of rows) {
    const name = row['name'];
    const defaults = defaultBlockData[name] ?? {};

    // Parse keywords from DataTable if provided, otherwise use defaults
    let keywords: string[] = defaults.keywords ?? [];
    if (row['keywords']) {
      try {
        keywords = JSON.parse(row['keywords']);
      } catch {
        keywords = row['keywords'].split(',').map((k: string) => k.trim());
      }
    }

    // Parse parent from DataTable if provided
    let parent: string[] | null = null;
    if (row['parent'] !== undefined && row['parent'] !== '') {
      try {
        parent = JSON.parse(row['parent']);
      } catch {
        parent = [row['parent']];
      }
    }

    await this.prisma.blockType.upsert({
      where: { name },
      update: {
        title: row['title'] ?? name,
        description: row['description'] ?? '',
        category: row['category'] ?? null,
        isDynamic: row['is_dynamic'] === 'true',
        apiVersion: row['api_version'] ? Number(row['api_version']) : 3,
        textdomain: row['textdomain'] ?? null,
        attributes: defaults.attributes ?? {},
        supports: defaults.supports ?? {},
        variations: defaults.variations ?? [],
        keywords,
        parent,
      },
      create: {
        name,
        title: row['title'] ?? name,
        description: row['description'] ?? '',
        icon: row['icon'] ?? null,
        category: row['category'] ?? null,
        isDynamic: row['is_dynamic'] === 'true',
        apiVersion: row['api_version'] ? Number(row['api_version']) : 3,
        textdomain: row['textdomain'] ?? null,
        attributes: defaults.attributes ?? {},
        providesContext: {},
        usesContext: [],
        supports: defaults.supports ?? {},
        keywords,
        parent,
        ancestor: null,
        styles: [],
        variations: defaults.variations ?? [],
        example: null,
        editorScriptHandles: [],
        scriptHandles: [],
        viewScriptHandles: [],
        editorStyleHandles: [],
        styleHandles: [],
      },
    });
  }
});
