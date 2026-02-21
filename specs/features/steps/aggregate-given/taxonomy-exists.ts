import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下分類法：', async function (this: CustomWorld, table: DataTable) {
  // Taxonomies are built-in (category, post_tag, nav_menu).
  // Store the taxonomy slugs in this.ids for later reference so query steps can look them up.
  for (const row of table.hashes()) {
    this.memo.set(`taxonomy_${row['slug']}`, row);
  }
});
