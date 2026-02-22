# Domain-Services Migration Analysis Report

Generated per `00-System-Database-Migration-Analysis.core.md` checklist.

---

## Feature 1: InsertPageRecord

**Feature File**: `specs/features/api-endpoint/pages/domain-services/insert-page-record.feature`  
**DBML**: `specs/erm.dbml`

### 第一階段：Feature × DBML 檢查

| 檢查清單 | 結果 |
|----------|------|
| 1. 新資料概念 | No |
| 2. 新狀態流轉 | No |
| 3. 歷史追蹤 | No |
| 4. 關聯變更 | No |
| 5. 查詢優化 | No |

**結果**：✅ 一致

Feature 使用既有 `posts` 表（type=PAGE）、`users` 表。所需欄位（title, type, status, comment_status, ping_status, author_id, parent_id, menu_order, password, template, published_at）皆已定義於 DBML。

### 第二階段：ORM Models × DBML 檢查

**Model: Post**  
檔案：`wpnext/prisma/schema.prisma`

| DBML 欄位 | 型別 | 約束 | ORM 狀態 |
|-----------|------|------|----------|
| id | varchar | pk | ✅ |
| author_id | varchar | not null, ref | ✅ |
| title | varchar | not null | ✅ |
| slug | varchar | not null | ✅ |
| status | post_status | not null, default DRAFT | ✅ |
| type | post_type | not null, default POST | ✅ |
| comment_status | open_closed | not null, default OPEN | ✅ |
| ping_status | open_closed | not null, default OPEN | ✅ |
| parent_id | varchar | ref | ✅ |
| menu_order | int | not null, default 0 | ✅ |
| password | varchar | nullable | ✅ |
| template | varchar | default '' | ✅ |
| published_at | timestamp | nullable | ✅ |
| published_at_gmt | timestamp | nullable | ✅ |
| created_at, updated_at, created_at_gmt, updated_at_gmt | timestamp | not null | ✅ |

**結果**：✅ 完全一致

### 最終決策

**決策**：GO

---

【若為 GO】下一步行動：

1. 執行 Migration：無需新 Migration（posts 表已存在）
2. 進入測試階段 → 01-System-Feature-to-Step-Definition-Template

---

## Feature 2: CreateApplicationPassword

**Feature File**: `specs/features/api-endpoint/application-passwords/domain-services/application-passwords-create-application-password.feature`  
**DBML**: `specs/erm.dbml`

### 第一階段：Feature × DBML 檢查

| 檢查清單 | 結果 |
|----------|------|
| 1. 新資料概念 | No |
| 2. 新狀態流轉 | No |
| 3. 歷史追蹤 | No |
| 4. 關聯變更 | No |
| 5. 查詢優化 | No |

**結果**：✅ 一致

Feature 使用既有 `application_passwords` 表、`users` 表。所需欄位（id, user_id, name, app_id, password_hash, last_used, last_ip, created_at）皆已定義於 DBML。

### 第二階段：ORM Models × DBML 檢查

**Model: ApplicationPassword**  
檔案：`wpnext/prisma/schema.prisma`

| DBML 欄位 | 型別 | 約束 | ORM 狀態 |
|-----------|------|------|----------|
| id | varchar | pk | ✅ |
| user_id | varchar | not null, ref | ✅ |
| name | varchar | not null | ✅ |
| app_id | varchar | nullable | ✅ |
| password_hash | varchar | not null | ✅ |
| last_used | timestamp | nullable | ✅ |
| last_ip | varchar | nullable | ✅ |
| created_at | timestamp | not null, default now() | ✅ |

**結果**：✅ 完全一致

### 最終決策

**決策**：GO

---

【若為 GO】下一步行動：

1. 執行 Migration：無需新 Migration（application_passwords 表已存在）
2. 進入測試階段 → 01-System-Feature-to-Step-Definition-Template

---

## Batch Script Usage

To run analysis on all 399 domain-services features:

```bash
# List all feature paths
./scripts/run-domain-services-migration-analysis.sh

# Output manifest JSON (for tooling)
./scripts/run-domain-services-migration-analysis.sh --manifest

# Sample 5 random paths
./scripts/run-domain-services-migration-analysis.sh --sample 5
```

Each feature must be analyzed individually through the `00-System-Database-Migration-Analysis.core.md` prompt. The script provides the file list; invoke the prompt with each Feature File path as input.
