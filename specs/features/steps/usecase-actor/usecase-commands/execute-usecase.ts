// UseCase-Command: 執行 UseCase
// Handler: prompts/usecase-actor/e2e-usecase-actor/handlers/UseCase-Command-Handler.core.md

import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import path from 'node:path';

// 專案根目錄（從 specs/features/steps/usecase-actor/usecase-commands/ 往上 5 層）
const PROJECT_ROOT = path.resolve(__dirname, '..', '..', '..', '..', '..');
const SRC_DIR = path.join(PROJECT_ROOT, 'wpnext', 'src');

// UseCase 名稱 → { usecase file, class name, deps key → service info }
const USECASE_REGISTRY: Record<string, {
  usecasePath: string;
  className: string;
  depsMap: Record<string, { servicePath: string; className: string }>;
}> = {
  'list-application-passwords': {
    usecasePath: path.join(SRC_DIR, 'usecases', 'list-application-passwords'),
    className: 'ListApplicationPasswordsUseCase',
    depsMap: {
      listApplicationPasswordsService: {
        servicePath: path.join(SRC_DIR, 'services', 'application-passwords'),
        className: 'ListApplicationPasswordsService',
      },
    },
  },
  'create-application-password': {
    usecasePath: path.join(SRC_DIR, 'usecases', 'create-application-password'),
    className: 'CreateApplicationPasswordUseCase',
    depsMap: {
      createApplicationPasswordService: {
        servicePath: path.join(SRC_DIR, 'services', 'application-passwords'),
        className: 'CreateApplicationPasswordService',
      },
    },
  },
  'get-application-password': {
    usecasePath: path.join(SRC_DIR, 'usecases', 'get-application-password'),
    className: 'GetApplicationPasswordUseCase',
    depsMap: {
      getApplicationPasswordService: {
        servicePath: path.join(SRC_DIR, 'services', 'application-passwords'),
        className: 'GetApplicationPasswordService',
      },
    },
  },
  'update-application-password': {
    usecasePath: path.join(SRC_DIR, 'usecases', 'update-application-password'),
    className: 'UpdateApplicationPasswordUseCase',
    depsMap: {
      updateApplicationPasswordService: {
        servicePath: path.join(SRC_DIR, 'services', 'application-passwords'),
        className: 'UpdateApplicationPasswordService',
      },
    },
  },
  'delete-application-password': {
    usecasePath: path.join(SRC_DIR, 'usecases', 'delete-application-password'),
    className: 'DeleteApplicationPasswordUseCase',
    depsMap: {
      deleteApplicationPasswordService: {
        servicePath: path.join(SRC_DIR, 'services', 'application-passwords'),
        className: 'DeleteApplicationPasswordService',
      },
    },
  },
  'delete-all-application-passwords': {
    usecasePath: path.join(SRC_DIR, 'usecases', 'delete-all-application-passwords'),
    className: 'DeleteAllApplicationPasswordsUseCase',
    depsMap: {
      deleteAllApplicationPasswordsService: {
        servicePath: path.join(SRC_DIR, 'services', 'application-passwords'),
        className: 'DeleteAllApplicationPasswordsService',
      },
    },
  },
};

/**
 * 為 Domain Service 建立 spy wrapper：記錄呼叫並轉發至真實 Service（或 stub）。
 */
function createServiceSpy(
  world: CustomWorld,
  serviceClassName: string,
  realService: { execute: (cmd: unknown) => Promise<unknown> },
) {
  return {
    execute: async (command: unknown) => {
      world.serviceCallOrder.push(serviceClassName);
      world.serviceCalls[serviceClassName] = { called: true, lastArgs: [command] };
      return realService.execute(command);
    },
  };
}

When('UseCase 執行 {word}', async function (this: CustomWorld, usecaseName: string) {
  const entry = USECASE_REGISTRY[usecaseName];
  if (!entry) {
    throw new Error(`Unknown UseCase: ${usecaseName}. Add it to USECASE_REGISTRY.`);
  }

  // 1. 動態載入 UseCase class
  const usecaseModule = require(entry.usecasePath);
  const UseCaseClass = usecaseModule[entry.className];

  // 2. 重置呼叫記錄
  this.serviceCallOrder = [];
  this.serviceCalls = {};

  // 3. 建構 deps：優先用 stubs，fallback 到 spy-wrapped 真實 Service
  const deps: Record<string, unknown> = {};
  for (const [depsKey, serviceInfo] of Object.entries(entry.depsMap)) {
    const stubKey = serviceInfo.className;
    if (this.serviceStubs[stubKey]) {
      deps[depsKey] = createServiceSpy(this, stubKey, this.serviceStubs[stubKey]);
    } else {
      const serviceModule = require(serviceInfo.servicePath);
      const ServiceClass = serviceModule[serviceInfo.className];
      const realService = new ServiceClass(this.prisma);
      deps[depsKey] = createServiceSpy(this, stubKey, realService);
    }
  }

  // 4. 執行 UseCase
  const useCase = new UseCaseClass(deps);
  try {
    this.lastResult = await useCase.execute(this.useCaseParams);
    this.lastError = null;
  } catch (error) {
    this.lastResult = null;
    this.lastError = error as Error;
  }
});
