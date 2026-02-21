# 專案結構 — Next.js TypeScript Patterns

> 對應核心結構：`../../../shared/project-structure.core.md`

---

## 應用程式碼結構

```
${NEXTJS_ROOT}/
├── src/
│   ├── app/
│   │   └── api/              # Next.js API Routes (App Router)
│   ├── services/             # Domain Services / Business Logic
│   └── ports/                # （選用）Port interfaces + co-located Adapters
│       └── <capability>/     # 例如 stripe/, email/, storage/
│           ├── <name>-port.ts        # Port 介面
│           ├── real-<name>.ts        # Production adapter
│           └── fake-<name>.ts        # Test adapter（fake）
├── prisma/
│   ├── schema.prisma         # Prisma Schema（須與 erm.dbml 一致）
│   └── migrations/           # Prisma 自動產生的 migration
├── package.json              # 由 create-next-app 產生
├── tsconfig.json             # 由 create-next-app 產生
├── tsconfig.cucumber.json    # Cucumber 測試專用 tsconfig（path alias）
├── next.config.ts            # 由 create-next-app 產生
└── cucumber.js               # Cucumber-js 設定檔（載入路徑、requireModule）
```

---

## 測試 Support 結構

```
specs/features/
├── support/
│   ├── config.ts                               # 設定模組（OCP：options bag 動態傳遞）
│   ├── world.ts                                # Cucumber World（共享狀態）
│   ├── hooks.ts                                # 生命週期 Hooks（只依賴介面）
│   ├── types/
│   │   └── toml.d.ts                           # toml 套件型別宣告
│   ├── database/                               # 軸一：資料庫在哪裡跑
│   │   ├── database-strategy.ts                # DatabaseStrategy 介面（永不修改）
│   │   ├── resolve-database-strategy.ts        # Factory（加一行 = 新增策略）
│   │   └── *-strategy.ts                       # 具體策略
│   └── deployment/                             # 軸二：應用程式部署在哪裡
│       ├── deployment-strategy.ts              # DeploymentStrategy 介面（永不修改）
│       ├── resolve-deployment-strategy.ts      # Factory（加一行 = 新增策略）
│       └── *-strategy.ts                       # 具體策略
└── helpers/
    └── jwtHelper.ts                            # JWT token 生成器
```

---

**適用框架**：TypeScript + Cucumber-js + Prisma + Next.js (App Router)
