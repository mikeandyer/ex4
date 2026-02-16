---
name: oop-association-prod
description: 從 UML 類別圖產出產品程式碼——依照 10-oop-association 知識庫的實作 SOP 逐步實作關聯關係。可與 10b 平行執行。
args:
  OUTPUT_DIR: src
  CLASS_DIAGRAM_FILE: specs/uml/class-diagram.drawio
input: .drawio 類別圖（來自 OOD 階段產出）
output: ${OUTPUT_DIR}/ 下對應的類別程式碼檔案
---

# OOP 技法二：關聯——產品程式碼

> **前置知識：請先閱讀 `10-oop-association.md` 了解核心概念、擁有方/被動方、基數實作、集合保護、Nullable 型別、常見陷阱。**

---

## 執行流程

### 第一步：接收輸入

1. 讀取 `.drawio` 類別圖（`${CLASS_DIAGRAM_FILE}`）。
2. 確認程式語言（Python）。
3. 列出所有類別、屬性、操作。
4. 列出所有**關聯關係**（實線），記錄方向性與基數。

### 第二步：分類所有關聯

將每條關聯歸類，並辨識擁有方：

```
【關聯分類】

單向關聯：
- ClassA → ClassB (基數: 0..1)
- ClassC → ClassD (基數: 0..*)
...

雙向關聯：
- ClassE ↔ ClassF (基數: 0..1 對 0..1)
  擁有方：ClassE
  被動方：ClassF
- ClassG ↔ ClassH (基數: 1..* 對 0..*)
  擁有方：ClassG
  被動方：ClassH
...
```

辨識擁有方的原則（參照 10-oop-association 知識庫）：
- 語意上的「擁有者」或「管理者」
- 業務邏輯較複雜的那一方

### 第三步：逐一實作

對每條關聯，依照基數選擇正確的實作模式：

#### 3a. 決定屬性型別

| 基數 | Python 屬性型別 | 初始化 |
|------|----------------|--------|
| `1..1` | 直接型別 | 建構子注入 |
| `0..1` | `Optional[X] = None` | 預設 None |
| `1..*` | `list[X]` | 建構子注入 + 驗證 `len >= 1` |
| `0..*` | `list[X]` | 空集合 `[]` |

#### 3b. 單向關聯

- 在持有方宣告屬性
- 提供 setter / getter

#### 3c. 雙向關聯

1. **被動方**：實作 `_set_xxx` 或 `_add_xxx` / `_remove_xxx`（只更新自己，不反向呼叫）
2. **擁有方**：實作業務方法（如 `set_pet` / `remove_pet` 或 `join` / `leave`），負責更新自己 + 呼叫對方的被動方方法
3. **Clean Before Update**：建立新關聯前先清除舊關聯
4. **建構子守護基數**：基數 ≥ 1 → 建構子必傳 + 驗證

#### 3d. 集合保護

- Getter 回傳 `tuple(self._xxx)` 不可變副本
- 不直接暴露內部 `list` / `set`

### 第四步：展示結果

請用戶確認程式碼，然後輸出至 `${OUTPUT_DIR}/`。

---

## 完成條件

1. 所有關聯關係皆已實作（單向、雙向、一對多、多對多）。
2. 雙向關聯皆已辨識擁有方與被動方，擁有方負責一致性。
3. 所有 `0..1` 屬性標記 `Optional`，使用前檢查 `is not None`。
4. 所有集合屬性的 getter 回傳不可變副本（`tuple()`）。
5. 建構子守護基數侷限（基數 ≥ 1 → 必傳 + 驗證）。
6. 領養/棄養用獨立方法（如 `set_pet` / `remove_pet`），語意明確。
7. 程式碼可執行且無語法錯誤。
8. 用戶已確認實作結果。
