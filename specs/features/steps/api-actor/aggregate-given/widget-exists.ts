import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下小工具：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    const widgetId = row['id'];
    const sidebarId = row['sidebar'] ?? 'sidebar-1';

    // Ensure sidebar exists
    await this.prisma.sidebar.upsert({
      where: { id: sidebarId },
      update: {},
      create: {
        id: sidebarId,
        name: sidebarId,
        status: 'active',
      },
    });

    await this.prisma.widget.upsert({
      where: { id: widgetId },
      update: {
        idBase: row['id_base'] ?? 'text',
        sidebarId,
      },
      create: {
        id: widgetId,
        idBase: row['id_base'] ?? 'text',
        sidebarId,
        instance: row['instance'] ? JSON.parse(row['instance']) : null,
        sortOrder: 0,
      },
    });

    this.ids.set(widgetId, widgetId);
  }
});
