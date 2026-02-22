import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Built-in WordPress post types — managed in the API route as hardcoded data.
const BUILTIN_SLUGS = new Set(['post', 'page', 'attachment']);

Given('系統中有以下文章類型：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  this.memo.set('post_types', rows);
  // Post types are code-registered (程式碼註冊), not stored in DB.
  // Built-in types (post, page, attachment) are always available via the API.
  // Custom post types are persisted to the Option table so the API can serve them.
  for (const row of rows) {
    const slug = row['slug'];
    if (slug && !BUILTIN_SLUGS.has(slug)) {
      // Parse taxonomies JSON string if present
      let taxonomies: string[] = [];
      if (row['taxonomies']) {
        try {
          taxonomies = JSON.parse(row['taxonomies']) as string[];
        } catch {
          taxonomies = row['taxonomies'].split(',').map((t: string) => t.trim());
        }
      }

      const typeData = {
        slug,
        name: row['name'] ?? slug,
        description: row['description'] ?? '',
        hierarchical: row['hierarchical'] === 'true',
        has_archive: row['has_archive'] === 'true',
        taxonomies,
        rest_base: row['rest_base'] ?? `${slug}s`,
        rest_namespace: row['rest_namespace'] ?? 'wp/v2',
        icon: row['icon'] ?? null,
        viewable: true,
        capabilities: {},
        supports: { title: true, editor: true },
        labels: { name: row['name'] ?? slug, singular_name: slug },
        visibility: { show_in_rest: true, public: true },
      };

      await this.prisma.option.upsert({
        where: { optionName: `post_type_${slug}` },
        update: { optionValue: JSON.stringify(typeData) },
        create: {
          optionName: `post_type_${slug}`,
          optionValue: JSON.stringify(typeData),
          autoload: false,
        },
      });
    }
  }
});
