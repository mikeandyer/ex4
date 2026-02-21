# 05 - Infrastructure Strategy Discovery: Code Patterns (Cucumber-js + Next.js)

## Tech Stack

- TypeScript + Cucumber-js + Next.js (App Router) + Prisma

---

## 初始化：具體檔案讀取清單

執行探索流程前，必須讀取以下檔案：

| 步驟 | 檔案路徑 | 目的 |
|------|---------|------|
| 1 | `${TEST_CONFIG_PATH}` | 識別現有策略軸與已註冊策略 |
| 2 | `${DB_STRATEGY_REGISTRY}` | DatabaseStrategy registry |
| 3 | `${DEPLOYMENT_STRATEGY_REGISTRY}` | DeploymentStrategy registry |
| 4 | `${DB_STRATEGY_INTERFACE}` | DatabaseStrategy 介面定義 |
| 5 | `${DEPLOYMENT_STRATEGY_INTERFACE}` | DeploymentStrategy 介面定義 |

> **變數定義來源**：`prompts/config.toml` 的 `[user-actor.cucumber-nextjs]` 區段

---

## OCP 實作模式

每個新策略必須遵循以下 TypeScript 模式：

```typescript
/** 本策略的設定選項型別（對應 [axis.<策略名稱>] 子表） */
interface XxxOptions {
  option_a?: string;
  option_b?: number;
}

export class XxxStrategy implements DatabaseStrategy /* 或 DeploymentStrategy */ {
  private get options(): XxxOptions {
    return config.database.options as XxxOptions; // 或 config.deployment.options
  }

  async start(): Promise<void> {
    const optA = process.env.XXX_OPTION_A ?? this.options.option_a ?? 'default';
    // ...
  }
  // ...
}
```

**覆蓋優先順序**：環境變數 > TOML 設定檔 > 策略內部硬編碼預設值

---

## 實作產出：具體檔案路徑

### 1. 策略實作檔案

```
${SUPPORT_DIR}/
├── database/
│   └── <策略名稱>-strategy.ts    ← 新增
└── deployment/
    └── <策略名稱>-strategy.ts    ← 新增
```

### 2. Registry 更新

在 `${DB_STRATEGY_REGISTRY}` 或 `${DEPLOYMENT_STRATEGY_REGISTRY}` 新增一行：

```typescript
'<策略名稱>': () => new XxxStrategy(),
```

### 3. TOML 設定更新

在 `${TEST_CONFIG_PATH}` 新增子表：

```toml
[database.<策略名稱>]
option_a = "default_value"
```

或：

```toml
[deployment.<策略名稱>]
option_a = "default_value"
```

### 4. Prompt patterns 更新（選用）

若策略具有通用價值（可跨專案複用），在 `strategies/` 目錄下建立對應的 `.patterns.md`：

```
${TECH_STACK_DIR}/strategies/
├── database/
│   └── <策略名稱>.patterns.md    ← 新增（供未來專案參考）
└── deployment/
    └── <策略名稱>.patterns.md    ← 新增（供未來專案參考）
```

---

## OCP at Every Layer：具體檔案清單

| 層 | 新增策略需要… | 具體檔案 |
|----|-------------|---------|
| 架構決策文件（Prompt 層） | **零修改** | `${TECH_STACK_DIR}/architecture-decision.md` |
| Prompt 策略（Prompt 層） | **新增一個檔案** | `${TECH_STACK_DIR}/strategies/<axis>/<名稱>.patterns.md` |
| 設定模組（程式碼層） | **零修改** | `${CONFIG_MODULE_PATH}` |
| 生命週期 Hooks（程式碼層） | **零修改** | `${HOOKS_PATH}` |
| 共享狀態模組（程式碼層） | **零修改** | `${WORLD_PATH}` |
| DatabaseStrategy 介面（介面層） | **零修改** | `${DB_STRATEGY_INTERFACE}` |
| DeploymentStrategy 介面（介面層） | **零修改** | `${DEPLOYMENT_STRATEGY_INTERFACE}` |
| Registry（Registry 層） | **新增一行** | `${DB_STRATEGY_REGISTRY}` / `${DEPLOYMENT_STRATEGY_REGISTRY}` |
| 測試設定檔（設定層） | **新增一個子表** | `${TEST_CONFIG_PATH}` |
| support 目錄（實作層） | **新增一個檔案** | `${DB_STRATEGY_DIR}/<名稱>-strategy.ts` / `${DEPLOYMENT_STRATEGY_DIR}/<名稱>-strategy.ts` |

### OCP 合規性檢查清單

產出完成後，必須驗證以下檔案**未被修改**：

| 檔案 | 預期狀態 |
|------|---------|
| `${CONFIG_MODULE_PATH}` | **未修改** |
| `${HOOKS_PATH}` | **未修改** |
| `${WORLD_PATH}` | **未修改** |
| `${DB_STRATEGY_INTERFACE}` | **未修改** |
| `${DEPLOYMENT_STRATEGY_INTERFACE}` | **未修改** |
| `${TECH_STACK_DIR}/architecture-decision.md` | **未修改** |

若任一檔案被修改，代表策略實作違反 OCP，必須重新設計。

---

## 完成條件展示格式

```
基礎設施策略探索已完成：

新增策略：
- [database] <策略名稱> — <技術描述>
- [deployment] <策略名稱> — <技術描述>

產出檔案：
- ${DB_STRATEGY_DIR}/<策略名稱>-strategy.ts
- ${DEPLOYMENT_STRATEGY_DIR}/<策略名稱>-strategy.ts
- ${DB_STRATEGY_REGISTRY}（+1 行 registry）
- ${DEPLOYMENT_STRATEGY_REGISTRY}（+1 行 registry）
- ${TEST_CONFIG_PATH}（+1 子表）

OCP 合規：${CONFIG_MODULE_PATH} / ${HOOKS_PATH} / ${WORLD_PATH} 零修改 ✓

使用方式：
DATABASE_STRATEGY=<名稱> DEPLOYMENT_STRATEGY=<名稱> ${TEST_CMD}
```

---

## 測試執行指令

```bash
# 預設（testcontainers-postgres × dev-server）
${TEST_CMD}

# 指定策略
DATABASE_STRATEGY=<名稱> DEPLOYMENT_STRATEGY=<名稱> ${TEST_CMD}
```

---

## 策略參考實作

已有的 `.patterns.md` 提供完整的策略參考實作：

- **Database strategies**: `strategies/database/*.patterns.md`
  - `testcontainers-postgres` — Testcontainers + PostgreSQL Docker 容器（預設）
  - `cloudsql-postgres` — Google Cloud SQL PostgreSQL
- **Deployment strategies**: `strategies/deployment/*.patterns.md`
  - `dev-server` — 本機 `next dev` 子程序（預設）
  - `vercel` — Vercel 託管部署
  - `gke` — GKE Kubernetes 叢集

建立新策略時，優先參考同軸的現有 `.patterns.md` 作為範本。

---

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
