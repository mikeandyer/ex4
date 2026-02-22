import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step Given 系統中有以下區塊模板：
 * @feature edit-site-export
 * @desc 建立 type=WP_TEMPLATE 的 posts 資料列
 * @table | slug | title | status |
 */
Given('系統中有以下區塊模板：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  // 取得 authorId — 使用 this.ids 中第一位已認證用戶
  const authorId = this.ids.values().next().value;
  if (!authorId) throw new Error('需要先認證用戶才能建立區塊模板');

  for (const row of rows) {
    const status = row['status'] ?? 'PUBLISH';

    await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Untitled',
        slug: row['slug'],
        content: row['content'] ?? '',
        status: status as any,
        type: 'WP_TEMPLATE' as any,
        publishedAt: status === 'PUBLISH' ? new Date() : null,
      },
    });
  }
});
