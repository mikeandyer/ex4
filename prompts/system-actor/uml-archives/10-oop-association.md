---
name: oop-association
description: OOP 技法二（關聯）的核心知識——單向/雙向關聯、擁有方與被動方、基數實作、集合保護、Nullable 型別。供 10a（產品程式碼）與 10b（測試程式碼）共同參照。
---

# OOP 技法二：關聯（Association）——知識庫

> **本文件是知識庫，不直接執行。** 產品程式碼請用 10a，測試程式碼請用 10b。兩者可平行執行，皆參照本文件的概念與範例。

```
                    ┌─────────────────────┐
                    │   UML 類別圖         │
                    │ （.drawio）          │
                    └──────┬──────────────┘
                           │
              ┌────────────┼────────────┐
              ▼                         ▼
   ┌──────────────────┐     ┌──────────────────────┐
   │ 10a: 產品程式碼   │     │ 10b: pytest 測試程式碼 │
   │ hero.py           │     │ test_hero.py          │
   │ pet.py            │     │ test_pet.py           │
   │ guild.py          │     │ test_guild.py         │
   └──────────────────┘     └──────────────────────┘
              │                         │
              └────────────┬────────────┘
                           ▼
                   pytest 執行驗證
                   測試程式碼 import 產品程式碼
                   確認侷限守護正確
```

---

## 核心概念

### 什麼是關聯？

**關聯（Association）** 是物件之間**持久的「擁有」關係**——一個物件長期持有另一個物件的引用。

| 特性 | 說明 |
|------|------|
| UML 表示 | 實線（有或無箭頭） |
| 關係性質 | 持久性——存在於物件的整個生命週期 |
| 實作方式 | 將關聯物件作為**類別屬性（field）** |
| 擁有關係 | 有——持有對方的引用 |

### 關聯 vs 依賴

| | 關聯（Association） | 依賴（Dependency） |
|---|---|---|
| 關係 | has-a（擁有） | uses-a（使用） |
| 生命週期 | 持久的 | 方法執行期間 |
| 程式表現 | 類別屬性（field） | 方法參數 |
| UML 表示 | 實線 | 虛線箭頭 |

### 關聯的兩個維度

| 維度 | 選項 | 說明 |
|------|------|------|
| 方向性 | 單向 / 雙向 | 一邊知道 vs 兩邊都知道 |
| 基數 | 0..1 / 1..1 / 0..* / 1..* | 持有多少個對方 |

---

## 一、基數（Cardinality）與實作對應

> **核心精神：基數決定了屬性的型別、初始化方式、以及是否需要在建構子中傳入。基數 ≥ 1 → 建構子必傳；基數含 0 → 可稍後設定。**

### 基數對應表

| 基數 | 意義 | Python 屬性型別 | 初始化方式 |
|------|------|----------------|-----------|
| `1..1` | 必須有且只有一個 | 直接型別（不可為 None） | **建構子注入**（物件一出生就必須持有） |
| `0..1` | 可有可無 | `Optional[Pet] = None` | 預設為 None，稍後透過方法設定 |
| `1..*` | 至少一個，可多個 | `list[Hero]`（或 `set`） | **建構子注入**（至少一個元素），驗證 `len >= 1` |
| `0..*` | 零到多個 | `list[Hero]`（或 `set`） | 空集合 `[]` |

### 建構子與基數的關係

> **物件在被創建出來的那一瞬間，就必須滿足所有侷限。如果基數最小值 ≥ 1，建構子就必須要求傳入對方，否則物件一出生就違反侷限。**

```python
# 1..1 — 英雄一定要有一隻寵物 → 建構子必傳
class Hero:
    def __init__(self, pet: 'Pet') -> None:
        if pet is None:
            raise ValueError("英雄必須擁有一隻寵物")
        self._pet = pet


# 0..1 — 英雄可以有一隻寵物 → 不需要在建構子中傳入
class Hero:
    def __init__(self) -> None:
        self._pet: Optional[Pet] = None  # 初始無寵物，稍後再養


# 1..* — 公會至少一位成員 → 建構子必傳 + 驗證
class Guild:
    def __init__(self, members: list['Hero']) -> None:
        if len(members) < 1 or len(members) > 10:
            raise ValueError("公會成員數量必須介於 1~10")
        self._members = list(members)  # 複製一份


# 0..* — 英雄可加入零到多個公會 → 空集合
class Hero:
    def __init__(self) -> None:
        self._guilds: list[Guild] = []
```

---

## 二、Nullable 型別（0..1 的守護）

> **0..1 基數代表「可有可無」，程式語言必須明確標記這個屬性有可能為 None／null，讓 IDE 和協作者知道：使用前必須先判斷。**

### Python 的 Nullable 標註

```python
from typing import Optional

class Hero:
    def __init__(self) -> None:
        self._pet: Optional[Pet] = None  # 0..1，明確標記可為 None
```

### 使用 0..1 屬性前必須檢查

```python
# Pet 的 eat 方法——owner 是 0..1，使用前必須檢查
def eat(self, fruit: 'Fruit') -> None:
    if self._owner is not None:
        self._owner.increase_hp(10)
```

> **不檢查就直接存取 None 的引用，會導致 AttributeError（Python）/ NullPointerException（Java）。Nullable 型別一定要標記，要不然很容易出 Bug。**

### 各語言 Nullable 對應

| 語言 | Nullable 標記方式 |
|------|------------------|
| Python | `Optional[Pet] = None`（`from typing import Optional`） |
| Kotlin | `Pet?`（問號後綴） |
| TypeScript | `Pet \| null`（Union Type） |
| Java | `@Nullable Pet`（註解標記） |

---

## 三、單向關聯（Unidirectional）

> **單向關聯非常簡單——只有一邊持有另一邊的引用，在屬性區宣告對方就行了。**

### 實作方式

```python
class Hero:
    def __init__(self) -> None:
        self._pet: Optional[Pet] = None  # 0..1 單向關聯

    def set_pet(self, pet: 'Pet') -> None:
        self._pet = pet

    @property
    def pet(self) -> Optional['Pet']:
        return self._pet
```

在單向關聯中，Hero 知道 Pet 的存在，但 Pet 不知道 Hero。Pet 類別中完全沒有任何關於 Hero 的引用。

---

## 四、雙向關聯（Bidirectional）

> **兩邊都持有對方的引用。這是關聯實作中最需要小心的部分。**

### 核心規則：擁有方與被動方

> **每條雙向關聯都必須辨識出誰是「擁有方（Owning Side）」，誰是「被動方（Passive Side）」。**

| 角色 | 職責 | 行為 |
|------|------|------|
| 擁有方（Owning Side） | 控制關聯的建立與斷開 | 主動更新自己的引用，**同時呼叫對方的 setter** |
| 被動方（Passive Side） | 接收更新 | 只更新自己的引用，**不反向呼叫** |

### 為什麼需要區分？

如果兩邊都「主動呼叫對方」，會造成無窮迴圈：

```
A.set_b(b) → b.set_a(a) → a.set_b(b) → b.set_a(a) → ...  # 無限迴圈！
```

**解法：** 只有擁有方主動呼叫對方，被動方單純接收。

### 如何決定擁有方？

> **通常像 Hero 這種「主人」、「控制者」比較有能力去判斷關聯建立的合法前提是不是有遵守，所以我們把複雜度全部都挪到擁有方的方法裡面。**

一般原則：
- **語意上的「擁有者」**——Hero 養 Pet → Hero 是擁有方
- **語意上的「管理者」**——Guild 管理成員 → Guild 是擁有方
- 如果兩邊語意等價，選擇**業務邏輯較複雜的那一方**作為擁有方

---

## 五、雙向關聯實作 SOP（0..1 對 0..1）

### 需求故事

> 每隻英雄可以有一隻寵物（Pet）。寵物吃任何一種水果的時候，英雄的血量都會增加 10 滴。每個寵物只能有一個主人（owner）。

### 類別圖

```
 ┌─────────────────────────────────────────┐              ┌──────────┐
 │                  Pet                    │  - - - - >   │  Fruit   │
 ├─────────────────────────────────────────┤              └──────────┘
 │ - name : string                        │
 ├─────────────────────────────────────────┤
 │ ● + eat(fruit : Fruit) : void          │
 └────────────────────┬────────────────────┘
                      │ 0..1
                      │
                      │ 0..1  - owner
                      │
 ┌────────────────────┴──────────────────────────────────┐
 │                         Hero                          │
 ├───────────────────────────────────────────────────────┤
 │ - level : int = 1 {>0, 永遠遵守 LevelSheet 等級對應}  │
 │ - totalExp : int = 0 {>= 0}                          │
 │ - hp : int = 100 {>=0}                               │
 ├───────────────────────────────────────────────────────┤
 │ ● + gainExp(exp: int, levelSheet: LevelSheet) : void  │
 │   + setHp(hp: int) : void                            │
 └───────────────────────────────────────────────────────┘

  擁有方：Hero（決定領養/棄養）
  被動方：Pet（被動接收主人設定）
```

### 步驟一：被動方的 setter

> **被動方的 setter 很單純——只更新自己的引用，不做反向呼叫。**

```python
class Pet:
    def __init__(self, name: str) -> None:
        self._name = name
        self._owner: Optional['Hero'] = None  # 0..1，被動方

    # 被動方的 setter — 只更新自己，不反向呼叫
    def _set_owner(self, owner: Optional['Hero']) -> None:
        self._owner = owner

    def eat(self, fruit: 'Fruit') -> None:
        # owner 是 0..1，使用前必須檢查
        if self._owner is not None:
            self._owner.increase_hp(10)

    @property
    def name(self) -> str:
        return self._name

    @property
    def owner(self) -> Optional['Hero']:
        return self._owner
```

### 步驟二：擁有方的操作——演進過程

> **擁有方負責完整的關聯管理——更新自己 + 通知對方。以下展示 set_pet 的演進過程，讓你理解為什麼最終要寫成那樣。**

#### 第一版：天真版（只處理新寵物）

```python
class Hero:
    def __init__(self) -> None:
        self._pet: Optional[Pet] = None

    def set_pet(self, pet: Pet) -> None:
        self._pet = pet
        pet._set_owner(self)  # 通知對方：你的主人是我
```

問題：如果傳入 None（棄養）會在 `pet._set_owner(self)` 炸掉。

#### 第二版：處理 None（棄養情境）

```python
def set_pet(self, pet: Optional[Pet]) -> None:
    if pet is None:
        # 棄養：要先告訴現有寵物「你沒主人了」
        if self._pet is not None:
            self._pet._set_owner(None)
        self._pet = None
    else:
        # 領養新寵物
        if self._pet is not None:
            self._pet._set_owner(None)  # 先棄養舊寵物
        self._pet = pet
        pet._set_owner(self)
```

問題：棄養邏輯重複，而且用 `set_pet(None)` 來表達棄養語意不清楚。

#### 第三版：拆分方法（最終版）

> **更好的做法就是你再開一個新的方法，來去非常明確的告訴 Hero 說「我就是要移除你身上的 Pet」。**

```python
class Hero:
    def __init__(self) -> None:
        self._pet: Optional[Pet] = None
        self._hp: int = 100

    # ===== 擁有方操作：領養 =====
    def set_pet(self, pet: 'Pet') -> None:
        """領養新寵物（pet 不可為 None，棄養請用 remove_pet）"""
        if pet is None:
            raise ValueError("請使用 remove_pet() 來棄養寵物")

        # 先棄養現有寵物（如果有的話）
        if self._pet is not None:
            self._pet._set_owner(None)

        # 建立新關聯
        self._pet = pet
        pet._set_owner(self)

    # ===== 擁有方操作：棄養 =====
    def remove_pet(self) -> None:
        """棄養寵物——斷開雙向關聯"""
        if self._pet is not None:
            self._pet._set_owner(None)
            self._pet = None

    def increase_hp(self, amount: int) -> None:
        self._hp += amount

    @property
    def pet(self) -> Optional['Pet']:
        return self._pet

    @property
    def hp(self) -> int:
        return self._hp
```

### 步驟三：處理邊界情況

| 情境 | 擁有方操作 | 說明 |
|------|-----------|------|
| 初次領養（原本無寵物） | `set_pet(new_pet)` | 直接建立新關聯 |
| 換寵物（已有舊寵物） | `set_pet(new_pet)` | 自動先棄養舊的，再領養新的 |
| 棄養 | `remove_pet()` | 明確的棄養方法，而非 `set_pet(None)` |

> **規則：Clean Before Update——建立新關聯前先清除舊關聯。永遠都要先去看有沒有現有寵物，如果有的話，要先跟牠說牠要被棄養了，然後再去看傳進來的 Pet 是不是代表有一個新的寵物。**

---

## 六、一對多雙向關聯（1..* 對 0..*）

### 需求故事

> 每位英雄現在可以加入很多個公會。每個公會都有一個名稱，並且每個公會的成員數的上限為 10 位，但是至少得要有一位英雄成員才可以成立這個公會。

### 類別圖

```
 ┌──────────────────────────────────────┐
 │               Guild                  │
 ├──────────────────────────────────────┤
 │                                      │
 ├──────────────────────────────────────┤     ┌───────────────────────────┐
 │ + join(member : Hero) : void  ●──────┼─────│ {該成員不隸屬於此公會}     │
 │ + leave(member : Hero) : void ●──────┼─────│ {該成員隸屬此公會}         │
 └──────────────────┬───────────────────┘     └───────────────────────────┘
                    │ 0..*
                    │
                    │ 1..10  - member
                    │
 ┌──────────────────┴──────────────────────────────────┐
 │                         Hero                          │
 ├───────────────────────────────────────────────────────┤
 │ - level : int = 1 {>0, 永遠遵守 LevelSheet 等級對應}  │
 │ - totalExp : int = 0 {>= 0}                          │
 │ - hp : int = 100 {>=0}                               │
 ├───────────────────────────────────────────────────────┤
 │ ● + gainExp(exp: int, levelSheet: LevelSheet) : void  │
 └───────────────────────────────────────────────────────┘

  擁有方：Guild（負責管理成員的加入/離開）
  被動方：Hero（被動接收公會的新增/移除）
```

### 被動方（Hero）

```python
class Hero:
    def __init__(self) -> None:
        self._guilds: list['Guild'] = []  # 0..*，被動方

    # 被動方方法——只更新自己，不反向呼叫
    def _add_guild(self, guild: 'Guild') -> None:
        self._guilds.append(guild)

    def _remove_guild(self, guild: 'Guild') -> None:
        self._guilds.remove(guild)

    @property
    def guilds(self) -> tuple['Guild', ...]:
        return tuple(self._guilds)  # 回傳不可變的 tuple
```

### 擁有方（Guild）

```python
class Guild:
    def __init__(self, name: str, members: list['Hero']) -> None:
        self._name = name

        # 建構子必須守護基數侷限 1..10
        if len(members) < 1 or len(members) > 10:
            raise ValueError("公會成員數量必須介於 1~10")

        self._members: list['Hero'] = []
        # 建構子中透過 join 建立雙向關聯
        for member in members:
            self._members.append(member)
            member._add_guild(self)  # 通知被動方

    def join(self, member: 'Hero') -> None:
        """加入公會——擁有方負責建立雙向關聯"""
        # 侷限：成員上限 10
        if len(self._members) >= 10:
            raise ValueError("公會成員已達上限 10 位")
        # 侷限：不可重複加入
        if member in self._members:
            raise ValueError("該英雄已是公會成員")

        self._members.append(member)
        member._add_guild(self)  # 通知被動方

    def leave(self, member: 'Hero') -> None:
        """離開公會——擁有方負責斷開雙向關聯"""
        # 侷限：成員下限 1
        if len(self._members) <= 1:
            raise ValueError("唯一成員無法離開公會")
        # 侷限：必須是成員才能離開
        if member not in self._members:
            raise ValueError("該英雄不是公會成員")

        self._members.remove(member)
        member._remove_guild(self)  # 通知被動方

    @property
    def name(self) -> str:
        return self._name

    @property
    def members(self) -> tuple['Hero', ...]:
        return tuple(self._members)  # 回傳不可變的 tuple

    @property
    def member_count(self) -> int:
        return len(self._members)
```

### 關鍵：建構子必須守護基數

> **如果建構子完全沒有傳 member 進來，那在 Guild 一開始被生成的時候，他是沒有任何的 members——這樣子就違反了基數上面的侷限。所以建構子一定要把 Hero 傳進來。**

---

## 七、集合保護

### 墨菲定律（Murphy's Law）

> **如果有任何一種可能可以破壞這個關聯的話，那根據墨菲定律，你的程式碼總有一天就會因為物件基數的問題而出錯。就算你不會犯錯，但你的其他同事也有可能會犯錯。所以你要把關聯的鐵壁守護好。**

### 問題：暴露內部集合

如果你把 `self._members` 這個 list 直接回傳出去，外面的人拿到這個 list 的時候，如果偷偷把 Hero 加進去的話，那不就直接破壞掉你的關聯上面的侷限了嗎？

```python
# 錯誤：直接暴露內部集合
@property
def members(self) -> list['Hero']:
    return self._members  # 外部可以 guild.members.append(hero) 繞過 join()！
```

### 解法：回傳不可變的副本

```python
# 正確：回傳不可變的 tuple
@property
def members(self) -> tuple['Hero', ...]:
    return tuple(self._members)  # 外部無法修改
```

### 資訊隱藏（Information Hiding）

> **為了不要讓資料結構的決策影響到外部 client，你乾脆就直接隱藏你用的資料結構。只回傳 tuple，你不用管我們到底使用的是 set 還是 list。這樣未來如果我們要偷偷的把 set 改成 list，client 也不會知道這件事情。**

在 Python 中，回傳 `tuple` 就是最佳的不可變集合形式——外部無法 append、remove，只能讀取。

---

## 八、資料結構選擇

| 基數 | 推薦資料結構 | 理由 |
|------|-------------|------|
| `0..*` / `1..*`（不允許重複） | `set` | 自動去重，不需要手動檢查 contains |
| `0..*` / `1..*`（有順序需求） | `list` | 保持順序 |
| 需要鍵值查詢 | `dict` | 快速以 key 查找 |
| 最基礎情況 | `list` | 簡單直覺，大多數情況足夠 |

> **最基礎的情況下，使用 list 其實就行了。如果你需要保證唯一性，使用 set 就可以直接避免重複加入。**

---

## 九、雙向關聯轉單向關聯

> **大家應該都知道要如何把雙向關聯改成單向關聯——做法很簡單。**

假設 Guild 是擁有方，從 Guild 單向存取 Hero：

1. **進到 Hero** → 把跟 Guild 相關的東西**全部刪掉**（`_guilds` 屬性、`_add_guild`、`_remove_guild`、`guilds` getter）
2. **回到 Guild** → 把建立雙向關聯的部分**全部刪掉**（`member._add_guild(self)` / `member._remove_guild(self)`）
3. **完成**——只有 Guild 自己知道有哪些 Members 就行了。

什麼時候可以轉單向？
- 當被動方**完全不需要知道**擁有方的存在
- 例：Guild 需要知道有哪些 Members，但 Hero 不需要知道自己屬於哪些 Guild

---

## 十、多種基數情境對照

> **雖然我一直在囉嗦各種大同小異的情境，但目的就是要讓你能夠慢慢內化，以至於能夠無招勝有招。未來你肯定不需要去背誦這些規則。**

### 0..1 對 0..1（Hero ↔ Pet）

```
Hero 0..1 ──── 0..1 Pet
```

- 兩端都可以為 None
- 擁有方 Hero：`set_pet(pet)` + `remove_pet()`
- 被動方 Pet：`_set_owner(owner)`
- 複雜點：set_pet 時要先檢查有無現有寵物，要先棄養再領養

### 1..1 對 0..1（Hero ↔ Pet，英雄一定有寵物）

```
Hero 1..1 ──── 0..1 Pet
```

- Hero 在建構子中**必須**傳入 Pet
- `remove_pet()` 不可呼叫（否則會破壞 1..1 侷限）
- 只允許 `set_pet(new_pet)` 換寵物（不可傳 None）

### 1..* 對 0..*（Guild ↔ Hero）

```
Guild 1..10 ──── 0..* Hero
```

- Guild 建構子**必須**傳入至少一位成員
- join 要驗證上限 + 不可重複
- leave 要驗證下限 + 必須是成員

### 0..* 對 0..*（多對多，兩端都可為零）

```
Hero 0..* ──── 0..* Pet（多位主人合養）
```

- 兩端都用集合（list/set）
- 擁有方用 `add_xxx` / `remove_xxx`
- 被動方一樣用 `_add_xxx` / `_remove_xxx`

---

## 迭代式建模

> **在 OOP 階段但是你發現之前迷糊了？那很簡單，你直接回到類別圖上，然後把你該抓的屬性抓進來。抓完再截圖一次，我們再繼續 OOP 吧。**

OOP 實作過程中發現類別圖有遺漏是正常的。不需要回到 OOD 完整重做，直接在類別圖上補上，然後繼續實作。

---

## 完整範例一：英雄與寵物（0..1 雙向關聯）

### 需求故事

> 每隻英雄都可以有一隻寵物（Pet）。
> 寵物的功能是，當寵物吃任何一種水果（Fruit）時，英雄的血量都會增加 10 滴。

### 類別圖

以下是從需求故事產出的 UML 類別圖，包含關聯、依賴、侷限標註與行為備註：

```
 ┌─────────────────────────────────────────┐              ┌──────────┐
 │                  Pet                    │  - - - - >   │  Fruit   │
 ├─────────────────────────────────────────┤              └──────────┘
 │ - name : string                        │
 ├─────────────────────────────────────────┤
 │ ● + eat(fruit : Fruit) : void          │
 └────────────────────┬────────────────────┘
                      │ 0..1
                      │
                      │ 0..1  - owner
                      │
 ┌────────────────────┴──────────────────────────────────┐          ┌──────────────────────────────┐
 │                         Hero                          │ - - - >  │         LevelSheet           │
 ├───────────────────────────────────────────────────────┤          ├──────────────────────────────┤
 │ - level : int = 1 {>0, 永遠遵守 LevelSheet 等級對應}  │          │                              │
 │ - totalExp : int = 0 {>= 0}                          │          ├──────────────────────────────┤
 │ - hp : int = 100 {>=0}                               │          │ + queryLevel(exp: int) : int●│
 ├───────────────────────────────────────────────────────┤          └──────────────────────────────┘
 │ ● + gainExp(exp: int, levelSheet: LevelSheet) : void  │
 │   + setHp(hp: int) : void                            │
 └───────────────────────────────────────────────────────┘

 ┌──────────────────────────────┐       ┌──────────────────────────────────────┐
 │ eat 行為備註：                │       │ gainExp 行為備註：                    │
 │  吃任何一種水果 (Fruit) 時，  │       │  {exp >= 0}                          │
 │  英雄血量都會增加 10 滴       │       │  totalExp += exp                     │
 └──────────────────────────────┘       │  透過 levelSheet 查表升等             │
                                        └──────────────────────────────────────┘
```

**圖中重點解讀**：

| 圖上元素 | 意義 |
|---------|------|
| Pet ─── Hero（實線） | **關聯**（Association）：持久的 has-a 關係 |
| `0..1` / `0..1` | 基數：英雄可有 0~1 隻寵物，寵物可有 0~1 個主人 |
| `- owner` | 角色名稱：Pet 持有的 Hero 引用，屬性名叫 `owner` |
| Pet - - -> Fruit（虛線） | **依賴**（Dependency）：Pet 的 eat 方法使用 Fruit（暫時性） |
| Hero - - -> LevelSheet（虛線） | **依賴**：Hero 的 gainExp 方法使用 LevelSheet（暫時性） |
| `+ setHp(hp: int)` | Hero 暴露 setHp 讓 Pet 可以幫主人加血（可見度需調整） |

### 產品程式碼

```python
# fruit.py
class Fruit:
    pass  # 需求完全沒有定義它的行為


# pet.py
from typing import Optional


class Pet:
    def __init__(self, name: str) -> None:
        self._name = name
        self._owner: Optional['Hero'] = None  # 0..1，被動方

    # ===== 被動方 setter =====
    def _set_owner(self, owner: Optional['Hero']) -> None:
        self._owner = owner

    # ===== 業務方法 =====
    def eat(self, fruit: 'Fruit') -> None:
        """寵物吃水果 → 主人血量 +10"""
        if self._owner is not None:
            self._owner.increase_hp(10)

    # ===== Getter =====
    @property
    def name(self) -> str:
        return self._name

    @property
    def owner(self) -> Optional['Hero']:
        return self._owner


# hero.py
from typing import Optional


class Hero:
    def __init__(self) -> None:
        self._hp: int = 100
        self._pet: Optional['Pet'] = None  # 0..1，擁有方

    # ===== 擁有方操作 =====
    def set_pet(self, pet: 'Pet') -> None:
        """領養新寵物"""
        if pet is None:
            raise ValueError("請使用 remove_pet() 來棄養")
        # Clean Before Update：先棄養現有寵物
        if self._pet is not None:
            self._pet._set_owner(None)
        # 建立新關聯
        self._pet = pet
        pet._set_owner(self)

    def remove_pet(self) -> None:
        """棄養寵物"""
        if self._pet is not None:
            self._pet._set_owner(None)
            self._pet = None

    def increase_hp(self, amount: int) -> None:
        self._hp += amount

    # ===== Getter =====
    @property
    def pet(self) -> Optional['Pet']:
        return self._pet

    @property
    def hp(self) -> int:
        return self._hp
```

### 測試程式碼

```python
# test_hero_pet.py
import pytest
from hero import Hero
from pet import Pet
from fruit import Fruit


class TestHeroPetAssociation:
    """測試 Hero ↔ Pet 雙向關聯"""

    def test_initial_no_pet(self):
        hero = Hero()
        assert hero.pet is None

    def test_set_pet_establishes_bidirectional(self):
        hero = Hero()
        cat = Pet("貓咪")
        hero.set_pet(cat)
        assert hero.pet is cat
        assert cat.owner is hero

    def test_remove_pet_clears_bidirectional(self):
        hero = Hero()
        cat = Pet("貓咪")
        hero.set_pet(cat)
        hero.remove_pet()
        assert hero.pet is None
        assert cat.owner is None

    def test_swap_pet(self):
        """換寵物 → 舊寵物的 owner 被清除"""
        hero = Hero()
        cat = Pet("貓咪")
        dog = Pet("小狗")
        hero.set_pet(cat)
        hero.set_pet(dog)
        assert hero.pet is dog
        assert dog.owner is hero
        assert cat.owner is None  # 舊寵物被棄養

    def test_pet_eat_increases_owner_hp(self):
        hero = Hero()
        cat = Pet("貓咪")
        hero.set_pet(cat)
        assert hero.hp == 100
        cat.eat(Fruit())
        assert hero.hp == 110

    def test_pet_eat_after_abandon_no_effect(self):
        """棄養後，寵物吃水果不再增加英雄血量"""
        hero = Hero()
        cat = Pet("貓咪")
        hero.set_pet(cat)
        hero.remove_pet()
        cat.eat(Fruit())
        assert hero.hp == 100  # 不變
```

---

## 完整範例二：公會與英雄（多對多雙向關聯）

### 需求故事

> 每位英雄可以加入很多公會（Guild），每個公會有一個名稱（Name）。
> 並且，每個公會的成員數上限為 10 位，但至少一位英雄才得以成立。

### 類別圖

以下是從需求故事產出的 UML 類別圖，包含關聯、基數、行為前提與侷限標註：

```
 ┌──────────────────────────────────────┐
 │               Guild                  │
 ├──────────────────────────────────────┤
 │                                      │
 ├──────────────────────────────────────┤     ┌───────────────────────────┐
 │ + join(member : Hero) : void  ●──────┼─────│ {該成員不隸屬於此公會}     │
 │ + leave(member : Hero) : void ●──────┼─────│ {該成員隸屬此公會}         │
 └──────────────────┬───────────────────┘     └───────────────────────────┘
                    │ 0..*
                    │
                    │ 1..10  - member
                    │
 ┌──────────────────┴──────────────────────────────────┐          ┌──────────────────────────────┐
 │                         Hero                          │ - - - > │         LevelSheet           │
 ├───────────────────────────────────────────────────────┤         ├──────────────────────────────┤
 │ - level : int = 1 {>0, 永遠遵守 LevelSheet 等級對應}  │         │                              │
 │ - totalExp : int = 0 {>= 0}                          │         ├──────────────────────────────┤
 │ - hp : int = 100 {>=0}                               │         │ + queryLevel(exp: int) : int●│
 ├───────────────────────────────────────────────────────┤         └──────────────────────────────┘
 │ ● + gainExp(exp: int, levelSheet: LevelSheet) : void  │
 └───────────────────────────────────────────────────────┘

 ┌─────────────────────────────────┐
 │ 備註：                          │
 │  可以加入很多公會或是離開公會     │
 └─────────────────────────────────┘
```

**圖中重點解讀**：

| 圖上元素 | 意義 |
|---------|------|
| Guild ─── Hero（實線） | **關聯**（Association）：持久的 has-a 關係（多對多） |
| `0..*`（Guild 端） | 英雄可加入 0 到多個公會 |
| `1..10`（Hero 端） | 公會必須有 1~10 位成員（基數侷限） |
| `- member` | 角色名稱：Guild 持有的 Hero 引用，屬性名叫 `member` |
| `{該成員不隸屬於此公會}` | join 的行為前提：不可重複加入 |
| `{該成員隸屬此公會}` | leave 的行為前提：必須是成員才能離開 |
| `●` 在 join/leave 旁 | 具體操作（●＝已定義行為，非抽象） |

### 產品程式碼

```python
# guild.py
class Guild:
    def __init__(self, name: str, members: list['Hero']) -> None:
        self._name = name

        # 建構子守護基數侷限 1..10
        if len(members) < 1 or len(members) > 10:
            raise ValueError("公會成員數量必須介於 1~10")

        self._members: list['Hero'] = []
        for member in members:
            self._members.append(member)
            member._add_guild(self)

    def join(self, member: 'Hero') -> None:
        if len(self._members) >= 10:
            raise ValueError("公會成員已達上限")
        if member in self._members:
            raise ValueError("該英雄已是公會成員")
        self._members.append(member)
        member._add_guild(self)

    def leave(self, member: 'Hero') -> None:
        if len(self._members) <= 1:
            raise ValueError("唯一成員無法離開公會")
        if member not in self._members:
            raise ValueError("該英雄不是公會成員")
        self._members.remove(member)
        member._remove_guild(self)

    @property
    def name(self) -> str:
        return self._name

    @property
    def members(self) -> tuple['Hero', ...]:
        return tuple(self._members)

    @property
    def member_count(self) -> int:
        return len(self._members)


# hero.py（被動方）
class Hero:
    def __init__(self, name: str) -> None:
        self._name = name
        self._guilds: list['Guild'] = []  # 0..*，被動方

    def _add_guild(self, guild: 'Guild') -> None:
        self._guilds.append(guild)

    def _remove_guild(self, guild: 'Guild') -> None:
        self._guilds.remove(guild)

    @property
    def name(self) -> str:
        return self._name

    @property
    def guilds(self) -> tuple['Guild', ...]:
        return tuple(self._guilds)
```

### 測試程式碼

```python
# test_guild.py
import pytest
from guild import Guild
from hero import Hero


class TestGuildInit:
    """測試建構子：物件一出生就必須滿足基數侷限"""

    def test_create_with_one_member(self):
        hero_a = Hero("A")
        guild = Guild("水球軟體學院", [hero_a])
        assert guild.member_count == 1
        assert guild in hero_a.guilds  # 雙向關聯已建立

    def test_create_with_no_members_should_raise(self):
        with pytest.raises(ValueError):
            Guild("空公會", [])

    def test_create_with_11_members_should_raise(self):
        heroes = [Hero(f"H{i}") for i in range(11)]
        with pytest.raises(ValueError):
            Guild("超額公會", heroes)


class TestGuildJoin:
    """測試 join：加入公會"""

    def test_join_member(self):
        hero_a = Hero("A")
        hero_b = Hero("B")
        guild = Guild("公會", [hero_a])
        guild.join(hero_b)
        assert guild.member_count == 2
        assert guild in hero_b.guilds

    def test_duplicate_join_should_raise(self):
        hero_a = Hero("A")
        guild = Guild("公會", [hero_a])
        with pytest.raises(ValueError):
            guild.join(hero_a)  # 重複加入

    def test_join_exceeds_max_should_raise(self):
        heroes = [Hero(f"H{i}") for i in range(10)]
        guild = Guild("滿員公會", heroes)
        with pytest.raises(ValueError):
            guild.join(Hero("H10"))  # 第 11 位


class TestGuildLeave:
    """測試 leave：離開公會"""

    def test_leave_member(self):
        hero_a = Hero("A")
        hero_b = Hero("B")
        guild = Guild("公會", [hero_a, hero_b])
        guild.leave(hero_a)
        assert guild.member_count == 1
        assert guild not in hero_a.guilds  # 雙向關聯已斷開

    def test_last_member_cannot_leave(self):
        hero_a = Hero("A")
        guild = Guild("公會", [hero_a])
        with pytest.raises(ValueError):
            guild.leave(hero_a)  # 唯一成員不可離開

    def test_non_member_cannot_leave(self):
        hero_a = Hero("A")
        hero_b = Hero("B")
        guild = Guild("公會", [hero_a])
        with pytest.raises(ValueError):
            guild.leave(hero_b)  # 不是成員
```

---

## 常見陷阱

### 陷阱一：雙向關聯忘記更新另一邊

| 錯誤 | 正確 |
|------|------|
| 只更新自己的引用 | 擁有方更新自己 + 呼叫對方的 setter |

**規則：雙向關聯的一致性由擁有方負責維護。**

### 陷阱二：沒有先斷舊關聯就建新關聯

| 錯誤 | 正確 |
|------|------|
| 直接 `self._pet = new_pet`（舊寵物還以為有主人） | 先 `self._pet._set_owner(None)`，再建立新關聯 |

**規則：Clean Before Update——換關聯時，先清除舊的再建立新的。**

### 陷阱三：0..1 屬性不檢查 None

| 錯誤 | 正確 |
|------|------|
| 直接 `self._owner.increase_hp(10)`（可能 AttributeError） | 先 `if self._owner is not None:` 再操作 |

**規則：所有 Optional 屬性使用前必須檢查 None。**

### 陷阱四：暴露內部集合

| 錯誤 | 正確 |
|------|------|
| `return self._members`（外部可以直接 append 繞過 join） | `return tuple(self._members)` |

**規則：對外返回集合時，使用不可變的副本（Python 用 `tuple()`）。墨菲定律——如果有任何可能破壞關聯，總有一天就會出錯。**

### 陷阱五：建構子忘記守護基數下限

| 錯誤 | 正確 |
|------|------|
| `Guild()` 無參數建構子（members 為空，違反 1..10） | `Guild(members: list[Hero])` 建構子傳入 + 驗證 `len >= 1` |

**規則：基數最小值 ≥ 1 的關聯，建構子必須要求傳入對方。**

### 陷阱六：棄養用 `set_pet(None)` 而非 `remove_pet()`

| 錯誤 | 正確 |
|------|------|
| `hero.set_pet(None)` 語意不清 | `hero.remove_pet()` 語意明確 |

**規則：開一個明確的方法（如 `remove_pet`）來表達移除關聯的語意，而非傳 None 進 setter。**

---

## 核心侷限

1. **擁有方負責一致性**：雙向關聯中，只有擁有方主動更新雙方引用。
2. **被動方不反向呼叫**：被動方的 setter 只更新自己，避免無限迴圈。
3. **Clean Before Update**：建立新關聯前先清除舊關聯。
4. **Null 安全**：0..1 基數的屬性標記 `Optional`，使用前必檢查 `is not None`。
5. **集合封裝**：不直接暴露內部集合，回傳 `tuple()` 不可變副本。
6. **建構子守護基數**：基數最小值 ≥ 1 → 建構子必須傳入對方並驗證。
7. **方法語意明確**：領養 `set_pet()` / 棄養 `remove_pet()`，不混用。
8. **資訊隱藏**：回傳抽象型別（`tuple`），不暴露內部用 `list` 還是 `set`。
