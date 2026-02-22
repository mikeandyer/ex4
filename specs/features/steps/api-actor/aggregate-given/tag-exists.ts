import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

function logicalIdToUuid(logicalId: string): string | undefined {
  const match = logicalId.match(/(\d+)$/);
  if (!match) return undefined;
  const num = parseInt(match[1], 10);
  // Use 0001 segment to distinguish tags from categories (0000) and comments (0002)
  return `00000000-0000-0000-0001-${String(num).padStart(12, '0')}`;
}

Given('系統中有以下標籤：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  const sortedRows = [...rows].sort((a, b) => {
    const idA = a['id'] ?? a['termId'] ?? '';
    const idB = b['id'] ?? b['termId'] ?? '';
    return idA.localeCompare(idB);
  });

  for (const row of sortedRows) {
    const refId = row['id'] ?? row['termId'];
    const explicitId = refId ? logicalIdToUuid(refId) : undefined;

    const term = await this.prisma.term.create({
      data: {
        ...(explicitId ? { id: explicitId } : {}),
        name: row['name'],
        slug: row['slug'] ?? row['name'].toLowerCase().replace(/\s+/g, '-'),
        taxonomy: 'TAG',
        description: row['description'] ?? null,
        count: row['count'] ? parseInt(row['count'], 10) : 0,
      },
    });

    if (refId) {
      this.ids.set(refId, term.id);
      this.memo.set(`termId_${refId}`, term.id);
    }
  }
});
