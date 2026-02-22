import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';


Then('區塊模式 registry 應包含 {string}', async function (this: CustomWorld, param1: string) {
    const result = this.lastResult as Record<string, unknown> | null;
    if (!result) throw new Error('No query result');
    const registry = result['registry'] ?? result['blockPatterns'] ?? result;
    const arr = Array.isArray(registry) ? registry : Object.keys(registry as object);
    if (!arr.some((x: unknown) => String(x) === param1)) {
      throw new Error(`Expected registry to contain ${param1}`);
    }
});
