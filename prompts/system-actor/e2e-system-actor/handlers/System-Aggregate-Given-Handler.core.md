# Aggregate-Given-Handler (System-Actor E2E Core)

## Trigger
Given 語句描述**Aggregate 的存在狀態**或**外部服務狀態**

**識別規則**：
- 語句中包含實體名詞 + 屬性描述
- 描述「某個東西的某個屬性是某個值」
- 常見句型（非窮舉）：「系統中有以下...」「的...為」「包含」「存在」「有」

**通用判斷**: 如果 Given 是在建立測試的初始資料狀態（而非執行動作），就使用此 Handler

## Task
建立 Aggregate 初始狀態到資料庫，或配置外部服務 Fake 的狀態。

兩條路線：
- **資料庫狀態** → 建立 ORM Model → Repository.save() → 儲存 ID 到測試上下文
- **外部服務狀態** → 配置 Fake Implementation 的回應行為

## E2E 特色
- 使用 ORM Model 對應 Aggregate
- 使用 Repository Pattern 操作資料庫
- 寫入真實的資料庫（由測試容器提供）
- 將 Aggregate 的自然鍵（natural key）和 ID 存入測試上下文
- 使用外部服務 Fake 配置非資料庫狀態

---

## Steps

### 資料庫狀態設置

1. 從測試上下文取得資料庫 Session
2. 識別 Aggregate 名稱
3. 從 DBML 提取: 屬性、型別、複合 Key、enum
4. 從 Gherkin 提取: Key 值、屬性值
5. 創建 ORM Model instance
6. 使用 Repository.save() 寫入資料庫
7. 將 ID 儲存到測試上下文（格式: `ids["{natural_key}"]`）

### 外部服務狀態設置

1. 從測試上下文取得外部服務 Fake
2. 識別要配置的外部服務
3. 設定 Fake 的回應行為
4. 不需要寫入資料庫

---

## Pattern Examples

### Pattern 1: 建立 Aggregate（DataTable）

```gherkin
Given 系統中有以下網站：
  | websiteId | siteName | industryTheme | status    | subdomain   |
  | WEB-001   | My Blog  | TECHNOLOGY    | DEPLOYING | my-blog-123 |
```

**意圖**：從 DataTable 讀取每一列，建立對應的 Aggregate instance 並寫入資料庫，最後儲存 ID。

### Pattern 2: 建立關聯 Aggregate（DataTable + 父物件關聯）

```gherkin
Given 網站 "WEB-001" 的部署日誌為：
  | stepName                 | status    |
  | PROVISION_INFRASTRUCTURE | completed |
  | INSTALL_WORDPRESS        | completed |
```

**意圖**：先取得或建立父 Aggregate（如 Deployment），再從 DataTable 建立子 Aggregate（如 DeploymentLog），建立時需做狀態映射。

### Pattern 3: 外部服務狀態（基礎設施）

```gherkin
Given 網站 "WEB-001" 的基礎設施狀態為 "unavailable"
```

**意圖**：配置基礎設施服務 Fake 的回應行為，不寫入資料庫。

### Pattern 4: 外部服務狀態（WordPress）

```gherkin
Given 網站 "WEB-001" 的 WordPress 狀態為 "stopped"
```

**意圖**：配置 WordPress 服務 Fake 的回應行為。

### Pattern 5: 外部服務狀態（資料庫連線）

```gherkin
Given 網站 "WEB-001" 的資料庫狀態為 "unreachable"
```

**意圖**：配置資料庫連線服務 Fake 的回應行為。

### Pattern 6: DNS 記錄衝突

```gherkin
Given 系統中已有以下 DNS 記錄：
  | subdomain   |
  | my-blog-123 |
```

**意圖**：配置 DNS 服務 Fake，讓其回報特定 subdomain 已存在。

---

## 外部服務 Fake 設計

### 概念

System-Actor 的 Feature File 中，部分 Given 語句描述的不是資料庫狀態，而是**外部服務的狀態**（基礎設施是否可用、WordPress 是否運行中、DNS 是否衝突等）。

這些狀態需要透過 **Fake 實作**（Port/Adapter 模式）來配置。

### 原則

1. Domain Service 依賴 Port Interface（抽象介面）
2. 測試環境注入 Fake Implementation
3. Given 步驟配置 Fake 的行為
4. When 步驟呼叫 Domain Service，Service 透過 Port 取得外部服務狀態

---

## Critical Rules

### R1: 必須查詢 DBML
在實作 Aggregate 的時候不能憑空猜測屬性名稱和型別。必須從 DBML 讀取完整的 Aggregate 定義。

### R2: 使用 ORM Model
必須使用 ORM Model，不能使用字典或普通類別。

### R3: 使用 Repository Pattern
必須透過 Repository 來操作資料庫，Repository 內部使用資料庫 Session。

### R4: 中文狀態映射到英文 enum
Gherkin 中的中文或小寫狀態值，要映射為資料庫中的英文大寫 enum 值。

### R5: 儲存 ID 到測試上下文
每個 Given 中創建的 Aggregate 都要將其 natural key 儲存到測試上下文的 ids 字典。

### R6: 從測試上下文取得 Session
必須從測試上下文取得資料庫 Session，不自己創建。

### R7: 使用 merge 而非 add
Repository.save() 應使用 merge 語意而非 add 語意，以支援 upsert。

### R8: 外部服務狀態使用 Fake
不寫入資料庫，改為配置 Fake 的行為。

---

## File Organization

### 建議的檔案結構

建立 Aggregate Given 步驟時，應按以下分類組織：

```
app/
├── models/                  # ORM Models
├── repositories/            # Repository 實作
└── ports/                   # Port Interfaces（抽象介面）

test/
├── helpers/                 # Fake Implementations
└── steps/
    └── aggregate_given/     # Aggregate Given Step Definitions
        ├── {aggregate}_fixture.py      # 資料庫狀態設置
        └── {service}_state.py          # 外部服務狀態設置
```

---

## Code Patterns

框架特定的程式碼範例（含 import patterns、decorator 語法、context 物件用法、完整程式碼範例）請參考：

→ `tech-stacks/behave-python/handlers/system-aggregate-given.patterns.md`

---

**文件建立日期**：2025-02-11
**文件版本**：System-Actor E2E Core Version 1.0
