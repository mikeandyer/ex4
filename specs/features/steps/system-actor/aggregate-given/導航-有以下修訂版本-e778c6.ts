import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { revisionRefToUuid } from '../helpers/post-given-helper';

Given('導航 {string} 有以下修訂版本：', async function (this: CustomWorld, param1: string, table: DataTable) {
  const parentId = this.ids.get(param1) ?? param1;
  const authorId = (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error('No user exists');
  const rows = table.hashes();
  for (let i = 0; i < rows.length; i++) {
    const row = rows[i];
    const revRef = row['id'] ?? row['key'] ?? row['revision_id'] ?? `REV-${String(i + 1).padStart(3, '0')}`;
    const revId = revisionRefToUuid(revRef);
    const title = row['title'] ?? `Revision ${i + 1}`;
    const content = row['content'] ?? '';
    await this.prisma.post.upsert({
      where: { id: revId },
      update: { parentId, type: 'REVISION', title, content },
      create: {
        id: revId,
        authorId,
        parentId,
        title,
        slug: `rev-${revRef}`,
        content,
        type: 'REVISION',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
      },
    });
    this.ids.set(revRef, revId);
  }
});
