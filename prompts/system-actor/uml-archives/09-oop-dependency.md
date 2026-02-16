---
name: oop-dependency
description: OOP 技法一（依賴）的核心知識——概念、實作 SOP、侷限守護、範例。供 09a（產品程式碼）與 09b（測試程式碼）共同參照。
---

# OOP 技法一：依賴（Dependency）——知識庫

> **本文件是知識庫，不直接執行。** 產品程式碼請用 09a，測試程式碼請用 09b。兩者可平行執行，皆參照本文件的概念與範例。

```
                    ┌─────────────────────┐
                    │   UML 類別圖         │
                    │ （.drawio）          │
                    └──────┬──────────────┘
                           │
              ┌────────────┼────────────┐
              ▼                         ▼
   ┌──────────────────┐     ┌──────────────────────┐
   │ 09a: 產品程式碼   │     │ 09b: pytest 測試程式碼 │
   │ hero.py           │     │ test_hero.py          │
   │ level_sheet.py    │     │ test_level_sheet.py   │
   └──────────────────┘     └──────────────────────┘
              │                         │
              └────────────┬────────────┘
                           ▼
                   pytest 執行驗證
                   測試程式碼 import 產品程式碼
                   確認侷限守護正確
```

---

## 按圖施工的哲學

> 「OOD 產出的設計藍圖提供約 60% 的完整度，OOP 階段填入剩餘 40% 的實作細節。」

按圖施工不是「照抄」，而是**分割擊破**——你已經知道有哪些類別、它們之間的關係、每個屬性的侷限。接下來的任務就是依照每種關係的實作規則，逐一寫出程式碼。

---

## 核心概念

### 什麼是依賴？

**依賴（Dependency）** 是物件之間最簡單的**動態關係**——一個物件在某個方法中「使用」另一個物件，但不擁有它。

| 特性 | 說明 |
|------|------|
| UML 表示 | 虛線箭頭（`--->`） |
| 關係性質 | 暫時性——只在方法執行期間存在 |
| 實作方式 | 將依賴物件作為**方法參數**傳入 |
| 擁有關係 | 無——不持有對方的引用 |

### 依賴 vs 關聯

| | 依賴（Dependency） | 關聯（Association） |
|---|---|---|
| 關係 | uses-a（使用） | has-a（擁有） |
| 生命週期 | 方法執行期間 | 持久的 |
| 程式表現 | 方法參數 | 類別屬性（field） |
| UML 表示 | 虛線箭頭 | 實線 |

---

## 實作 SOP

### 第一步：按圖施工——開出所有類別的模板

> **核心精神：直接看著類別圖，機械式地將每個類別的「模板（Template）」翻譯為程式碼。此步驟不思考任何邏輯，純粹搬運藍圖。**

#### 做什麼

對類別圖中的**每個類別**，建立對應的檔案，並宣告以下三項：

1. **類別名稱**：一個類別對應一個檔案。
2. **所有屬性**：包含型別與初始值／預設值（若類別圖上有標註）。此時僅宣告欄位，**不實作侷限邏輯**。
3. **所有操作簽名**：包含方法名稱、參數（名稱與型別）、回傳型別。此時僅宣告簽名，**不實作方法體**（留空或 TODO）。

#### 特殊類別的處理

| 類別圖上的標記 | 程式碼對應 |
|--------------|-----------|
| 一般類別 | `class ClassName` |
| 抽象類別（斜體類別名） | 使用語言的抽象關鍵字（如 Java: `abstract class`、Python: `ABC`） |
| 抽象操作（斜體操作名） | 宣告為抽象方法，不提供實作 |
| 列舉（Enum） | 使用語言的 enum 語法，宣告所有列舉值 |
| 繼承關係（子類別） | 使用語言的繼承語法（如 `extends`、`(ParentClass)`） |

#### 範例

```python
# 1. 看類別圖 → Hero 有 3 個屬性、1 個操作
class Hero:
    _level: int = 1
    _total_experience: int = 0
    _hp: int = 100

    def gain_experience(self, experience: int, level_sheet: 'LevelSheet') -> None:
        pass  # TODO: 稍後實作

# 2. 看類別圖 → LevelSheet 有 1 個操作、無屬性
class LevelSheet:
    def query_level(self, total_experience: int) -> int:
        pass  # TODO: 稍後實作
```

#### 不做什麼

- **不實作侷限**：`level > 0` 等不變條件留到第二步處理。
- **不實作方法體**：方法內部邏輯留到後續步驟。
- **不思考關係的實作方式**：依賴、關聯等如何實作留到對應步驟。
- 此步驟的產出就是一組「**有骨架、無血肉**」的類別檔案。

### 語言對應表

> **OOP 的設計規則是語言無關的，但語法慣例因語言而異。** 請依據你所選的程式語言，將下表的概念轉換為對應語法：

| OOP 概念 | Python 語法 |
|----------|-----------|
| 私有屬性 | `self._level: int`（單底線 `_` 前綴 = 慣例私有） |
| 私有 setter（統一設置點） | `def _set_level(self, level: int) -> None:` |
| 公開 getter | `@property` + `def level(self) -> int: return self._level` |
| 拋出例外 | `raise ValueError("...")` |
| 建構子 | `def __init__(self):` |
| 子類別呼叫父類別建構子 | `super().__init__(number)` |
| 抽象類別 | `class Player(ABC):` + `from abc import ABC, abstractmethod` |
| 抽象方法 | `@abstractmethod` + `def decide(self) -> Decision:` |
| Nullable 型別（0..1 關聯） | `self._pet: Optional[Pet] = None` |

---

### 第二步：辨識屬性侷限（不變條件）

> **核心精神：侷限是「永遠都不可以被破壞的條件」。從類別圖上抓到的每一個侷限，都是珍貴的領域知識，你在程式中必須有紀律地守護好它們。**

#### 做什麼

逐一審視第一步中宣告的每個屬性，從類別圖的標註與需求故事中辨識出它的侷限：

1. **所有屬性設為私有**——外部不可直接存取，這是封裝的基本原則。
2. **為每個屬性標註其侷限**——以註解寫在屬性旁邊。
3. **區分三種侷限層級**：

| 侷限層級 | 定義 | 辨識方式 | 範例 |
|----------|------|---------|------|
| 單一屬性侷限 | 該屬性自身必須滿足的條件 | 類別圖上的侷限標註 | `level > 0`、`totalExperience >= 0` |
| 跨屬性侷限 | 多個屬性之間的關聯條件 | 需求故事中的規則 | `level 必須符合 totalExperience 對應的等級` |
| 跨實體侷限 | 必須由持有者（外部類別）來驗證的條件 | 關係上的基數或唯一性侷限 | `Player 的 number 在 Game 中必須唯一` |

4. **辨識無侷限的屬性**——若某個屬性沒有任何侷限（如 `name: string`），標註為「無侷限」，後續不需要建立 setter 守護。

#### 範例

```python
class Hero:
    _level: int           # 侷限：level > 0
    _total_experience: int # 侷限：total_experience >= 0
    _hp: int              # 侷限：hp >= 0
    # 跨屬性侷限：level 必須永遠遵守 LevelSheet 中 total_experience 對應的等級

class Pet:
    _name: str            # 無侷限
```

#### 不做什麼

- **不實作守護邏輯**——此步驟只做辨識與標註，setter 留到第三步。
- **不遺漏任何屬性**——每個屬性都必須明確判斷「有侷限」或「無侷限」。

---

### 第三步：建立統一設置點——守護屬性侷限

> **核心精神：每個有侷限的屬性，都必須有一個統一的設置點（Setter）。不管是建構子、方法內部、還是任何地方要修改這個屬性，都只能透過這個統一入口。這就是「紀律」。**

#### 做什麼

對第二步中標註「有侷限」的每個屬性，建立對應的 setter：

1. **Setter 必須是私有的**——外部不可直接呼叫 setter，只能透過具有明確業務意義的操作（如 `gain_experience`）來間接觸發屬性修改。
2. **Setter 內部驗證侷限**——若新的值違反侷限，立刻拋出例外（或語言慣用的錯誤處理方式，如 Golang 的 error return）。
3. **驗證通過才設值**——先判斷、再賦值，確保屬性永遠處於合法狀態。

#### Setter 的模板

```python
# 單一屬性侷限 —— 以 _set_xxx 命名私有 setter
def _set_total_experience(self, exp: int) -> None:
    if exp < 0:
        raise ValueError("經驗值不可為負")
    self._total_experience = exp

def _set_level(self, level: int) -> None:
    if level <= 0:
        raise ValueError("等級必須大於 0")
    self._level = level

# 無侷限的屬性——setter 可省略驗證，直接賦值
def _set_hp(self, hp: int) -> None:
    self._hp = hp
```

#### 跨屬性侷限的處理

跨屬性侷限無法在單一 setter 中完整驗證（因為可能依賴外部物件，如 LevelSheet）。處理方式：

- 在相關的**業務方法**中驗證（如 `gain_experience` 裡同時更新 total_experience 和 level）。
- 或建立獨立的驗證方法。
- 此步驟中先以 `# TODO: 跨屬性侷限，稍後在業務方法中守護` 標記。

#### Getter 的原則

> **Setter 要小氣，Getter 可以大方一點。**

- 有需要對外暴露的屬性 → 提供公開 getter。
- Setter 保持私有，不開放外部直接修改——要修改必須經過有業務意義的操作。

```python
# 使用 @property 裝飾器
@property
def level(self) -> int:
    return self._level

@property
def total_experience(self) -> int:
    return self._total_experience
```

#### 為什麼要統一設置點？

- **紀律**：所有地方（建構子、方法內部）修改屬性都走同一條路，無一例外。
- **安全**：侷限的驗證邏輯只寫一次，不會遺漏。
- **可追蹤**：所有屬性修改都集中在一個入口，方便排查問題。
- **維護性**：光是做到統一設置點，程式碼就已經 80 分以上。

---

### 第四步：實作建構子

> **核心精神：物件在被創建出來的那一瞬間，就必須滿足所有侷限。建構子是物件的「出生證明」，必須透過 setter 設定初始值，確保物件一出生就合法。**

#### 做什麼

1. **建構子內部必須透過 setter 設值**——即使是初始化，也不可以直接賦值（如 `self._level = 1`），必須走統一設置點（如 `self._set_level(1)`）。這就是紀律。
2. **根據屬性的特性決定建構子參數**：

| 屬性特性 | 建構子設計 | 範例 |
|----------|-----------|------|
| 有明確的預設值 / 初始值 | 不需要外部傳入，建構子內部直接透過 setter 設定預設值 | `self._set_level(1)` |
| 必須由外部提供（無合理預設值） | 作為建構子參數傳入 | `def __init__(self, name: str)` → `self._name = name` |
| 關聯的對端基數為 1（一定要有） | **必須**在建構子中傳入，否則物件一出生就違反侷限 | `def __init__(self, members: list[Hero])` → 因為 members 基數 1..10 |
| 關聯的對端基數含 0（可以沒有） | **不需要**在建構子中傳入，可稍後透過 setter 設定 | `pet` 為 0..1 → 預設為 `None` |

3. **若所有屬性都有預設值**——可以提供無參數建構子。

#### 範例

```python
# 所有屬性皆有預設值 → 無參數建構子
class Hero:
    def __init__(self) -> None:
        self._set_level(1)
        self._set_total_experience(0)
        self._set_hp(100)
        self._pet: Optional[Pet] = None  # 0..1，預設為 None

# name 無預設值、必須由外部提供 → 參數化建構子
class Pet:
    def __init__(self, name: str) -> None:
        self._name = name  # name 無侷限，直接賦值即可

# members 基數為 1..10 → 參數化建構子 + 驗證
class Guild:
    def __init__(self, members: list[Hero]) -> None:
        if len(members) < 1 or len(members) > 10:
            raise ValueError("公會成員數量必須介於 1~10")
        self._members = list(members)

# 子類別 → 建構子必須呼叫父類別建構子
class AIPlayer(Player):
    def __init__(self, number: int) -> None:
        super().__init__(number)
```

#### 不做什麼

- **不跳過 setter 直接賦值**——即使在建構子中，有侷限的屬性也必須走 setter。
- **不忽略基數侷限**——如果類別圖上某個關聯的最小基數 ≥ 1，建構子就必須要求傳入對方，否則物件一出生就違反侷限。

### 第五步：實作依賴方法（含前提驗證）

依賴的物件作為**方法參數**傳入。方法入口先驗證前提條件：

```python
# 依賴：Hero 使用 LevelSheet 來查詢等級
def gain_experience(self, experience: int, level_sheet: LevelSheet) -> None:
    # 前提驗證
    if experience < 0:
        raise ValueError("獲得的經驗值不可為負")

    # 業務邏輯
    self._set_total_experience(self._total_experience + experience)

    # 依賴物件的使用：查詢等級表
    new_level = level_sheet.query_level(self._total_experience)
    self._set_level(new_level)
```

**注意**：
- `level_sheet` 不是 Hero 的屬性，只是方法參數 → 這就是**依賴**
- Hero 不擁有 LevelSheet，只是在 `gain_experience` 時「使用」它
- 方法結束後，Hero 與 LevelSheet 之間的關係就消失了

---

## 侷限層級

| 層級 | 說明 | 驗證位置 | 範例 |
|------|------|---------|------|
| 屬性侷限 | 單一屬性的不變條件 | setter 內部 | `level > 0` |
| 跨屬性侷限 | 多個屬性之間的關係 | 相關的 setter 或獨立驗證方法 | `level 必須符合 totalExperience 對應的等級` |
| 行為前提侷限 | 方法的輸入條件 | 方法入口 | `gainExperience 的 experience >= 0` |

---

## 範例：英雄與等級表

### 需求故事

> 英雄（Hero）有經驗值（Exp）、等級（Level），以及血量（HP）。
> 經驗值從 0 開始計算、等級從 1 開始、血量從 100 開始。
> 每當英雄獲得新的經驗值（Gain Exp）時，會根據等級表，來計算不同總和經驗值其對應的等級。
> 等級表上，每一千經驗值換算成新的一等：EXP 0 → 1 等、EXP 1000 → 2 等。

### 類別圖

以下是從需求故事產出的 UML 類別圖，包含侷限標註與行為備註：

```
+------------------------------------------------------+             +---------------------------+
|                        Hero                          |   - - - >   |        LevelSheet         |
+------------------------------------------------------+             +---------------------------+
| - level : int = 1 {>0, 永遠遵守 LevelSheet 等級對應} |             |                           |
| - totalExp : int = 0 {>= 0}                         |             +---------------------------+
| - hp : int = 100 {>= 0}                             |             | + queryLevel(exp: int)    |
+------------------------------------------------------+             |   : int                   |
| ● + gainExp(exp: int, levelSheet: LevelSheet): void  |             +---------------------------+
+------------------------------------------------------+

  ┌─────────────────────────────┐               ┌──────────────────────────────────────┐
  │ gainExp 行為備註：           │               │ LevelSheet 備註：                     │
  │  {exp >= 0}                 │               │  每一千經驗值換算成新的一等            │
  │  totalExp += exp            │               │  e.g. EXP 0 → 1 等                  │
  │  透過 levelSheet 查表升等    │               │       EXP 1000 → 2 等               │
  └─────────────────────────────┘               └──────────────────────────────────────┘
```

**圖中重點解讀**：

| 圖上元素 | 意義 |
|---------|------|
| `- level : int = 1` | 私有屬性，預設值 1 |
| `{>0}` | 侷限標註：level 永遠 > 0 |
| `{永遠遵守 LevelSheet 等級對應}` | 跨屬性侷限：level 必須符合 totalExp 在 LevelSheet 中的對應等級 |
| `- - - >` (虛線箭頭) | Hero **依賴** LevelSheet（不擁有，只在方法中使用） |
| `● + gainExp(...)` | 具體操作（●＝已定義行為，非抽象） |
| 行為備註方塊 | 記錄操作的前提條件與內部步驟 |

### 領域知識

- 每 1000 經驗值 = 1 等級（由 LevelSheet 定義）
- `totalExperience >= 0`
- `level > 0`
- `gainExperience` 的參數 `experience >= 0`

### 完整產品程式碼

```python
class LevelSheet:
    def query_level(self, total_experience: int) -> int:
        return (total_experience // 1000) + 1


class Hero:
    def __init__(self) -> None:
        self._set_level(1)
        self._set_total_experience(0)
        self._set_hp(100)

    # ===== 統一設置點 =====
    def _set_level(self, level: int) -> None:
        if level <= 0:
            raise ValueError("等級必須大於 0")
        self._level = level

    def _set_total_experience(self, exp: int) -> None:
        if exp < 0:
            raise ValueError("經驗值不可為負")
        self._total_experience = exp

    def _set_hp(self, hp: int) -> None:
        self._hp = hp

    # ===== 依賴方法 =====
    def gain_experience(self, experience: int, level_sheet: LevelSheet) -> None:
        if experience < 0:
            raise ValueError("獲得的經驗值不可為負")
        self._set_total_experience(self._total_experience + experience)
        new_level = level_sheet.query_level(self._total_experience)
        self._set_level(new_level)

    # ===== Getter =====
    @property
    def level(self) -> int:
        return self._level

    @property
    def total_experience(self) -> int:
        return self._total_experience

    @property
    def hp(self) -> int:
        return self._hp
```

### 完整測試程式碼

```python
# test_hero.py
import pytest
from hero import Hero
from level_sheet import LevelSheet


class TestHeroInit:
    """測試建構子：物件一出生就必須滿足所有侷限"""

    def test_initial_state(self):
        hero = Hero()
        assert hero.level == 1
        assert hero.total_experience == 0
        assert hero.hp == 100


class TestGainExperience:
    """測試 gain_experience：正常流程 + 邊界條件"""

    def test_gain_zero_experience(self):
        """獲得 0 EXP → 狀態不變"""
        hero = Hero()
        level_sheet = LevelSheet()

        hero.gain_experience(0, level_sheet)
        assert hero.total_experience == 0
        assert hero.level == 1

    def test_gain_experience_no_level_up(self):
        """獲得 100 EXP → totalExp=100, 未達升等門檻, level 仍為 1"""
        hero = Hero()
        level_sheet = LevelSheet()

        hero.gain_experience(100, level_sheet)
        assert hero.total_experience == 100
        assert hero.level == 1

    def test_gain_experience_level_up(self):
        """累積獲得 1000 EXP → 剛好升等, level 變為 2"""
        hero = Hero()
        level_sheet = LevelSheet()

        hero.gain_experience(100, level_sheet)
        hero.gain_experience(900, level_sheet)
        assert hero.total_experience == 1000
        assert hero.level == 2


class TestGainExperienceConstraintViolation:
    """測試違反侷限：傳入不合法值必須拋出 ValueError"""

    def test_negative_experience_should_raise(self):
        """傳入負數經驗值 → ValueError"""
        hero = Hero()
        level_sheet = LevelSheet()

        with pytest.raises(ValueError):
            hero.gain_experience(-200, level_sheet)
```

### 預期測試結果

```
$ pytest test_hero.py -v

test_hero.py::TestHeroInit::test_initial_state                        PASSED
test_hero.py::TestGainExperience::test_gain_zero_experience           PASSED
test_hero.py::TestGainExperience::test_gain_experience_no_level_up    PASSED
test_hero.py::TestGainExperience::test_gain_experience_level_up       PASSED
test_hero.py::TestGainExperienceConstraintViolation::test_negative_experience_should_raise  PASSED

5 passed
```

---

## 常見陷阱

### 陷阱一：不透過 setter 直接修改屬性

| 錯誤 | 正確 |
|------|------|
| `self._level = new_level` | `self._set_level(new_level)` |

**規則：所有屬性修改都必須走統一設置點，包含 `__init__` 內部。**

### 陷阱二：忘記前提驗證

| 錯誤 | 正確 |
|------|------|
| 直接使用方法參數進行運算 | 方法入口先驗證所有前提條件 |

**規則：每個方法的參數侷限都要在入口檢查，不符合立刻 `raise ValueError`。**

### 陷阱三：把依賴當成關聯

| 錯誤 | 正確 |
|------|------|
| `self._level_sheet = level_sheet`（存為屬性） | `def gain_experience(self, ..., level_sheet: LevelSheet)`（作為參數傳入） |

**規則：依賴是暫時的「使用」關係，不是持久的「擁有」關係。類別圖上是虛線就用參數傳入，實線才用屬性。**

---

## 核心侷限

1. **屬性全部私有（`_` 前綴）**：外部不可直接存取。
2. **統一設置點（`_set_xxx`）**：有侷限的屬性必須透過私有 setter 修改，setter 內驗證侷限。
3. **前提驗證**：方法入口檢查所有參數侷限，不符合立刻 `raise ValueError`。
4. **依賴用參數傳入**：不把依賴物件存為類別屬性。
5. **`__init__` 走 setter**：確保物件建立時就滿足所有侷限。
