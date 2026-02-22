// UseCase-Given Pattern B: Service 錯誤模擬
// Handler: prompts/usecase-actor/e2e-usecase-actor/handlers/UseCase-Given-Handler.core.md
//
// 匹配步驟：
//   Given ListApplicationPasswordsService 回傳錯誤
//   Given CreateApplicationPasswordService 回傳錯誤
//   Given GetApplicationPasswordService 回傳錯誤
//   Given UpdateApplicationPasswordService 回傳錯誤
//   Given DeleteApplicationPasswordService 回傳錯誤
//   Given DeleteAllApplicationPasswordsService 回傳錯誤

import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('{word} 回傳錯誤', async function (this: CustomWorld, serviceClass: string) {
  // TODO: 建立 stub，當該 Service 被呼叫時拋出錯誤
  // stub 儲存至 this.serviceStubs，由 usecase-commands/execute-usecase.ts 消費
  this.serviceStubs[serviceClass] = {
    execute: async () => { throw new Error(`${serviceClass} failed`); },
  };
});
