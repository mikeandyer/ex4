import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下分類：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    let parentId: string | null = null;
    if (row['parent'] && row['parent'] !== '0') {
      parentId = this.ids.get(row['parent']) ?? row['parent'];
    }

    let deterministicId: string | undefined;
    const refId = row['id'] ?? row['termId'];
    if (refId) {
      const numMatch = refId.match(/(\d+)$/);
      if (numMatch) {
        const num = parseInt(numMatch[1], 10);
        deterministicId = `00000000-0000-0000-0000-${String(num).padStart(12, '0')}`;
      }
    }

    const slug = row['slug'] ?? row['name'].toLowerCase().replace(/\s+/g, '-');
    const data = {
      name: row['name'],
      slug,
      taxonomy: 'CATEGORY' as const,
      description: row['description'] ?? null,
      count: row['count'] ? Number(row['count']) : 0,
      parentId,
    };
    const term = deterministicId
      ? await this.prisma.term.upsert({
          where: { id: deterministicId },
          update: data,
          create: { ...data, id: deterministicId },
        })
      : await this.prisma.term.create({ data });

    if (refId) {
      this.ids.set(refId, term.id);
      this.memo.set(`termId_${refId}`, term.id);
    }
  }
});
