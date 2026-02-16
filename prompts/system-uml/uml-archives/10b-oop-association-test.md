---
name: oop-association-test
description: 從 UML 類別圖直接推導 pytest 驗證測試——確認關聯的方向性、基數侷限、雙向一致性、集合保護皆正確。可與 10a 平行執行。
args:
  OUTPUT_DIR: src
  CLASS_DIAGRAM_FILE: specs/uml/class-diagram.drawio
input: .drawio 類別圖（來自 OOD 階段產出）——與 10a 共用同一份類別圖
output: ${OUTPUT_DIR}/ 下對應的 pytest 測試檔案（如 test_hero.py、test_guild.py）
---

# OOP 技法二：關聯——驗證測試

> **前置知識：請先閱讀 `10-oop-association.md` 了解核心概念、擁有方/被動方、基數實作、集合保護。**
>
> **本提示與 10a（產品程式碼）平行執行。** 測試是根據類別圖上的「規格」寫的，不是根據「實作」寫的。

---

## 為什麼需要驗證測試？

> **關聯比依賴更容易出錯——雙向一致性、基數侷限、集合保護、Null 安全，每一個都是潛在的 bug 來源。測試是證明關聯守護正確的唯一方法。**

關聯實作中需要驗證的重點：
- **雙向一致性**：擁有方建立/斷開關聯後，兩端引用是否一致
- **基數侷限**：建構子守護、方法內守護（上限/下限）
- **集合保護**：getter 回傳的集合是否不可修改
- **Null 安全**：0..1 屬性的 None 處理是否正確
- **Clean Before Update**：換關聯時是否先清除舊關聯

---

## 測試設計原則

針對每條關聯，測試以下場景：

| 測試類型 | 目的 | 驗證方式 |
|---------|------|---------|
| 初始狀態 | 確認建構子正確設定關聯 | `assert` 關聯屬性值（None / 集合長度） |
| 建立關聯 | 確認雙向一致性 | `assert` 兩端引用指向正確物件 |
| 斷開關聯 | 確認雙方引用都被清除 | `assert` 兩端引用為 None / 不在集合中 |
| 換關聯 | 確認 Clean Before Update | `assert` 舊關聯已斷、新關聯已建 |
| 違反基數 | 確認侷限守護生效 | `pytest.raises(ValueError)` |
| 重複操作 | 確認不可重複加入 | `pytest.raises(ValueError)` |

---

## 實作 SOP

### 第一步：從類別圖推導關聯清單

直接閱讀類別圖（不需要看產品程式碼），整理出每條關聯的：

1. **方向性**：單向 / 雙向
2. **基數**：兩端各是什麼基數（0..1、1..1、0..*、1..*）
3. **角色名稱**：關聯線上的名稱標註（如 `owner`、`members`）
4. **擁有方 / 被動方**：誰負責管理關聯
5. **侷限**：基數上下限、行為前提（如不可重複加入）

### 第二步：設計測試案例

對每條關聯設計測試案例：

#### 單向關聯

| 測試 | 說明 |
|------|------|
| 初始值 | `0..1` → `assert xxx is None`；`0..*` → `assert len(xxx) == 0` |
| 設定關聯 | setter 後 getter 回傳正確物件 |

#### 雙向關聯（0..1 對 0..1）

| 測試 | 說明 |
|------|------|
| 初始無關聯 | 兩端皆為 None |
| 建立關聯 | `set_pet` 後，`hero.pet is cat` 且 `cat.owner is hero` |
| 斷開關聯 | `remove_pet` 後，兩端皆為 None |
| 換關聯 | `set_pet(dog)` 後，舊寵物 `cat.owner is None` |
| 業務邏輯 | 有關聯時效果生效（如寵物吃水果加血），無關聯時不生效 |

#### 雙向關聯（1..* 對 0..*）

| 測試 | 說明 |
|------|------|
| 建構子基數 | 傳入 0 個成員 → `pytest.raises(ValueError)` |
| 建構子基數 | 傳入超過上限 → `pytest.raises(ValueError)` |
| 建構子雙向 | 建構後，成員的 guilds 包含此公會 |
| join | 加入後 member_count 增加，被動方 guilds 包含此公會 |
| join 重複 | 同一成員重複 join → `pytest.raises(ValueError)` |
| join 超過上限 | 滿員後 join → `pytest.raises(ValueError)` |
| leave | 離開後 member_count 減少，被動方 guilds 不包含此公會 |
| leave 唯一成員 | 最後一位離開 → `pytest.raises(ValueError)` |
| leave 非成員 | 不是成員卻 leave → `pytest.raises(ValueError)` |

### 第三步：撰寫 pytest 測試檔案

- 每個被測試的類別對應一個測試檔案（如 `guild.py` → `test_guild.py`）
- 測試檔案放在 `${OUTPUT_DIR}/` 下
- 使用 `class Test...` 分組：
  - `TestXxxInit`：建構子初始狀態
  - `TestXxxAssociation`：關聯建立/斷開/換
  - `TestXxxConstraintViolation`：違反基數侷限
- 使用 `assert` 驗證正常流程
- 使用 `pytest.raises(ValueError)` 驗證違反侷限
- **雙向一致性必測**：每次建立/斷開關聯後，assert 兩端引用

### 第四步：執行測試並確認結果

1. 執行 `pytest ${OUTPUT_DIR}/test_*.py -v`
2. 確認所有測試通過
3. 若有失敗，檢查是產品程式碼的問題還是測試的問題

---

## 常見陷阱

### 陷阱一：只測單邊引用

| 錯誤 | 正確 |
|------|------|
| 只 assert `hero.pet is cat` | 同時 assert `hero.pet is cat` 和 `cat.owner is hero` |

**規則：雙向關聯的測試必須同時驗證兩端引用。**

### 陷阱二：不測斷開關聯後的狀態

| 錯誤 | 正確 |
|------|------|
| 只測 `set_pet` 建立關聯 | 也要測 `remove_pet` 後兩端皆為 None |

**規則：有建立就要有斷開，兩者都必須測試。**

### 陷阱三：不測換關聯的舊端

| 錯誤 | 正確 |
|------|------|
| 換寵物後只 assert 新寵物 | 同時 assert 舊寵物的 owner 已被清除為 None |

**規則：Clean Before Update 的效果必須在測試中驗證。**

### 陷阱四：不測建構子的基數守護

| 錯誤 | 正確 |
|------|------|
| 只測 join / leave | 也要測建構子傳入 0 個成員或超過上限 |

**規則：建構子是物件的「出生證明」，基數侷限在出生時就必須被守護。**

### 陷阱五：測試依賴產品程式碼的實作細節

| 錯誤 | 正確 |
|------|------|
| 測試 `_set_owner` 是否被呼叫（白箱） | 測試 `cat.owner is hero` 的值是否正確（黑箱） |

**規則：測試驗證的是「行為結果」，不是「內部實作方式」。測試只透過公開介面（getter、業務方法）來驗證。**

---

## 完成條件

1. 每條關聯的基數侷限都有對應的 pytest 測試案例。
2. 雙向關聯的建立/斷開/換都有兩端一致性測試。
3. 正常流程、邊界條件、違反侷限三類場景皆有覆蓋。
4. `pytest` 執行全部通過。
5. 違反侷限的測試使用 `pytest.raises(ValueError)` 確認例外拋出。
6. 用戶已確認測試結果。
