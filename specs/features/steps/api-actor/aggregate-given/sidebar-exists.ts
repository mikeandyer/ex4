import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下側邊欄：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    const widgets: string[] = row['widgets'] ? JSON.parse(row['widgets']) : [];

    await this.prisma.sidebar.upsert({
      where: { id: row['id'] },
      update: {
        name: row['name'] ?? row['id'],
        description: row['description'] ?? '',
        class: row['class'] ?? '',
        beforeWidget: row['before_widget'] ?? '',
        afterWidget: row['after_widget'] ?? '',
        beforeTitle: row['before_title'] ?? '',
        afterTitle: row['after_title'] ?? '',
        status: row['status'] ?? 'active',
      },
      create: {
        id: row['id'],
        name: row['name'] ?? row['id'],
        description: row['description'] ?? '',
        class: row['class'] ?? '',
        beforeWidget: row['before_widget'] ?? '',
        afterWidget: row['after_widget'] ?? '',
        beforeTitle: row['before_title'] ?? '',
        afterTitle: row['after_title'] ?? '',
        status: row['status'] ?? 'active',
      },
    });

    // Remove existing widgets for this sidebar, then re-create
    await this.prisma.widget.deleteMany({ where: { sidebarId: row['id'] } });

    for (let i = 0; i < widgets.length; i++) {
      const widgetId = widgets[i];
      const idBase = widgetId.replace(/-\d+$/, '');
      await this.prisma.widget.create({
        data: {
          id: widgetId,
          idBase,
          sidebarId: row['id'],
          sortOrder: i,
        },
      });
    }
  }
});

Given('系統中無已註冊側邊欄', async function (this: CustomWorld) {
  await this.prisma.widget.deleteMany({});
  await this.prisma.sidebar.deleteMany({});
});
