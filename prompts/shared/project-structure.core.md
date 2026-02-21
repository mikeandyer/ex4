# 專案結構 — 共用部分（Core）

> 此檔案為專案目錄結構的唯一真實來源（SSOT）。
> 技術特定的目錄結構（如 `${NEXTJS_ROOT}/`、`app/`、`prisma/`），
> 請參閱對應的 `prompts/rules/tech-stacks/{TECH_STACK}/project-structure.patterns.md`。

---

## 專案根目錄結構

```
（專案根目錄）
├── test-config.toml                  # 測試基礎設施設定檔（SSOT）
│
├── specs/
│   ├── erm.dbml                      # Schema SSOT（Aggregate 定義）
│   ├── api.yml                       # OpenAPI 規格（bundled，勿直接編輯）
│   ├── openapi/                      # OpenAPI 原始檔案（編輯此處）
│   │   ├── root.yml                  # Entry point（info, servers, tags, path $refs）
│   │   ├── shared/                   # 共用 schemas（Error, Revision）
│   │   └── resources/                # 每個 resource 一個檔案（與 api-endpoint/ 1:1 對應）
│   └── features/
│       ├── api-endpoint/             # Feature Files（依 API 分組）
│       │   └── <resource>/
│       │       ├── es.md             # Event Storming 文件
│       │       └── *.feature         # Gherkin Feature Files
│       ├── steps/                    # Step Definitions（目錄分類 + 一個 step 一個 module）
│       │   ├── aggregate_given/      # Given: 建立初始資料狀態
│       │   ├── commands/             # When: 寫入操作（Command）
│       │   ├── query/                # When: 讀取操作（Query）
│       │   ├── aggregate_then/       # Then: 驗證 DB 狀態
│       │   ├── readmodel_then/       # Then: 驗證查詢回傳值
│       │   └── common_then/          # Then: 操作成功/失敗
│       ├── helpers/                  # 測試輔助工具
│       └── support/                  # 測試框架 support 檔案
│
└── prompts/
    ├── config.toml                   # Prompt 系統 SSOT
    └── shared/
        └── project-structure.core.md # 本檔案
```

---

## Step Definitions 目錄分類

| 目錄 | 事件風暴部位 | 說明 |
|------|------------|------|
| `aggregate_given/` | Aggregate (Given) | 建立初始資料狀態（實體屬性值） |
| `commands/` | Command (When) | 寫入操作 |
| `query/` | Query (When) | 讀取操作（需要回傳值） |
| `aggregate_then/` | Aggregate (Then) | 驗證實體狀態（從 DB 查詢） |
| `readmodel_then/` | Read Model (Then) | 驗證查詢回傳值 |
| `common_then/` | Success/Failure (Then) | 操作成功/失敗 |

---

## 技術特定結構

應用程式碼目錄（API Routes、Services、ORM、Ports/Adapters）與測試 Support 結構，
請參閱對應的 `prompts/rules/tech-stacks/{TECH_STACK}/project-structure.patterns.md`。
