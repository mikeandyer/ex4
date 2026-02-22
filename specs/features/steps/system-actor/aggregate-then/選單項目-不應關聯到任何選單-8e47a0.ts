import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 不應關聯到任何選單', async function (this: CustomWorld, param1: string) {
    const id = this.ids.get(param1) ?? param1;
    const rels = await this.prisma.termRelationship.findMany({ where: { postId: id } });
    const navTerms = await this.prisma.term.findMany({ where: { taxonomy: 'NAV_MENU' } });
    const navIds = new Set(navTerms.map((t) => t.id));
    const linked = rels.filter((r) => navIds.has(r.termId));
    if (linked.length > 0) throw new Error(`Expected no menu links, got ${linked.length}`);

});
