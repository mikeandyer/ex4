---
name: ood-stage2-encapsulation-decoupling-extraction
description: 對 OOD 階段一產出的設計藍圖進行初步精煉——依據最小知識原則，透過封裝、解耦、萃取三個面向，獲得初步的彈性與維護性，更新 .drawio 類別圖。
args:
  OUTPUT_DIR: specs/uml
  CLASS_DIAGRAM_FILE: ${OUTPUT_DIR}/class-diagram.drawio
input: 需求故事（.md 檔案）+ 既有的 .drawio 類別圖（來自 06-ood-stage1 / 07-ood-sequence-diagram 的產出）
output: ${CLASS_DIAGRAM_FILE}（更新後，含可見度修飾、關聯方向調整、介面萃取）
---

# OOD 階段二：封裝、解耦、萃取

---

## 本階段的定位

OOD 總共四個環節：

| 環節 | 目標 | 狀態 |
|------|------|------|
| 階段一：循序圖梳理 | 先求跑——讓領域模型可以正確運行 | ✅ 已完成 |
| **階段二：封裝、解耦、萃取** | **初步精煉——獲得基本的彈性和維護性** | **⬅ 本 Prompt** |
| 階段三：設計模式 | 識別衝突約束，套用設計模式精準解衝突 | 後續 |
| 階段四：架構原則 | 根據大局勢選擇架構原則（SOLID、Clean Architecture 等） | 後續 |

### 本階段目標

讓 OOA 產出的領域模型開始擁有**初步的彈性和維護性**。不是套設計模式，而是先把常見的瑕疵修飾掉，讓類別結構有基本的乾淨度。

---

## 大原則：最小知識原則（Least Knowledge Principle）

整個精煉過程圍繞一個核心思想：

> **物件應該盡可能少地了解其他物件的內部細節。**

就像特務電影中的男主角，為了保護家庭，不告訴老婆他從事什麼危險行動——**知道得越少，改變發生時影響範圍就越小。**

最小知識原則透過三個面向來實踐：

```
最小知識原則
  │
  ├─ 面向一：封裝 ── 未雨綢繆，一開始就封好，不准耦合
  │
  ├─ 面向二：解耦 ── 亡羊補牢，設計已經耦合了，重構降低耦合程度
  │
  └─ 面向三：萃取 ── 更高層次，萃取抽象類別與介面，依賴抽象而非具體
```

---

## 面向一：封裝（Encapsulation）

### 核心概念

> **把所有的屬性都設為私有的可見度，如果有需要才透過操作（方法）查詢。**

封裝是**預防性**的做法——「我一開始就封好，不准你耦合」。不像解耦是事後修補，封裝從一開始就阻止不必要的耦合。

### 四種可見度（Visibility）

| 符號 | 可見度 | 英文 | 誰可以存取 | 開放程度 |
|------|--------|------|-----------|---------|
| `+` | 公開 | Public | 所有類別 | 最開放 |
| `~` | 包集 | Package | 同一 Package 內的類別 | 中等 |
| `#` | 受保護 | Protected | 自己與子類別 | 限制 |
| `-` | 私有 | Private | 只有自己 | 最封閉 |

### 封裝 SOP

```
逐一檢視每個類別的每個屬性
  │
  ├─ 預設：設為 Private（-）
  │
  ├─ 是否有其他類別需要存取此屬性？
  │   │
  │   ├─ 否 → 維持 Private，不需額外操作
  │   │
  │   └─ 是 → 提供「剛剛好」的查詢操作（方法）
  │           │
  │           ├─ 操作只暴露必要的資訊
  │           ├─ 不暴露內部資料結構
  │           └─ Client 只需知道「操作的契約」，不需知道實作細節
  │
  └─ 是否有子類別需要直接存取？
      │
      ├─ 否 → 維持 Private
      │
      └─ 是 → 有充分的設計理由時，升級為 Protected（#）
              （保守地給一些血緣的福利）
```

### 關鍵範例：玩家的手牌

**錯誤做法：** 將手牌屬性設為 Public

```
類別 玩家 {
  + 手牌: 牌[] （Public — 任何人都可直接存取陣列）
}

// 遊戲類別直接存取玩家的內部結構：
Player1.手牌[0].花色
```

**問題：** 遊戲類別不僅耦合了「手牌」屬性，還耦合了「陣列」這個資料結構。如果把手牌從陣列改成 LinkedHashSet，遊戲類別的程式碼直接編譯失敗。

**正確做法：** 將手牌屬性設為 Private，提供查詢操作

```
類別 玩家 {
  - 手牌: 牌[]  （Private — 外部無法直接存取）
  + 取得手牌(index: int): 牌  （只暴露「取得第 N 張牌」的契約）
}

// 遊戲類別透過操作存取：
Player1.取得手牌(0).花色
```

**結果：** 遊戲類別只知道「取得第 N 張牌」，完全不知道內部用什麼資料結構。即使手牌從陣列改成其他結構，遊戲類別完全不受影響。

### 操作區可見度標記

在 drawio 類別圖中，操作的可見度標記加在操作名稱前：

```
+ 公開操作(): void
# 受保護操作(): void
- 私有操作(): void
```

---

## 面向二：解耦（Decoupling）

### 核心概念

> **既然設計已經長成高度耦合的樣子，就必須重構、調整結構來降低耦合程度。**

解耦是**反應性**的做法——設計已經耦合了，需要修補。

### 策略一：去除雙向關聯

**原則：** 能用單向關聯就不要用雙向關聯。

| 關聯類型 | 表示 | 耦合度 | 複雜度 |
|---------|------|--------|--------|
| 雙向關聯 | A ↔ B | 高——雙方都知道對方 | 高——建立關係時兩邊都要維護 |
| 單向關聯 | A → B | 低——只有 A 知道 B | 低——只需維護一邊 |

**判斷 SOP：**

```
檢視每條雙向關聯
  │
  ├─ Q1: 是否存在「狀態雙向同步」的需求？
  │   │   （A 的狀態改變必須立刻反映到 B，且 B 的狀態改變也必須立刻反映到 A）
  │   │
  │   ├─ 是 → 維持雙向關聯（合理的耦合）
  │   │
  │   └─ 否 → 轉為單向關聯
  │           └─ 方向選擇：保留「主動使用方 → 被使用方」的方向
```

**範例：世界與怪物**

- 世界包含多個怪物（世界 → 怪物）
- 怪物受傷死亡時（HP ≤ 0），必須立刻通知世界移除自己（怪物 → 世界）
- **狀態雙向同步**：怪物的死亡狀態必須反映到世界 → 維持雙向關聯

### 策略二：不和朋友的朋友說話

**原則：** 物件應該只與直接相關的物件互動，不要存取朋友的朋友。

**判斷方式：** 過多的「.」（點運算子）是警訊。

```
a.b.c.doSomething()   ← 違反！a 在跟 c（朋友的朋友）說話
a.b.doSomething()       ← 正確！a 只跟 b（直接朋友）互動
```

**範例：駕駛、車子、引擎**

```
// ❌ 錯誤：駕駛直接存取引擎（朋友的朋友）
driver.car.engine.launch()
// 駕駛耦合了車子和引擎兩個類別，引擎改了駕駛就壞了

// ✅ 正確：車子提供啟動引擎的操作
driver.car.launchEngine()
// 駕駛只知道車子，引擎的細節由車子內部處理
```

**修復 SOP：**

```
發現多層「.」存取
  │
  ├─ 辨識出「朋友的朋友」是誰
  │
  ├─ 在「直接朋友」身上新增一個委派操作（Wrapper / Facade）
  │   └─ 該操作內部代為呼叫「朋友的朋友」
  │
  └─ 原始呼叫改為只跟「直接朋友」互動
```

### 策略三、四（補充）

| 策略 | 說明 | 備註 |
|------|------|------|
| 組合取代繼承 | 優先使用組合關係而非繼承關係 | 涉及設計模式，後續 Prompt 詳述 |
| 區分主動與被動物件 | 識別物件的主動/被動角色 | 涉及設計模式，後續 Prompt 詳述 |

---

## 面向三：萃取（Extraction）

### 核心概念

> **萃取抽象類別與介面，讓依賴指向抽象而非具體實作。**

萃取是最小知識原則的最高層次實踐——透過抽象化，讓物件連「對方是誰」都不需要知道，只需知道「對方能做什麼」。

### 與設計模式的關係

萃取和**依賴反轉原則（Dependency Inversion Principle）**以及**四人幫設計模式（GoF Design Patterns）**密切相關。每一個設計模式在套用的過程中，都必然涉及萃取。

### 萃取的基本判斷

```
檢視每條依賴或關聯
  │
  ├─ Q1: 被依賴的類別是否有多型的成分？
  │   │   （有多個子類別各自實作不同的行為）
  │   │
  │   ├─ 否 → 暫不萃取（目前不需要）
  │   │
  │   └─ 是 → Q2: Client 是否只依賴共通的行為契約？
  │       │
  │       ├─ 是 → 萃取為抽象類別或介面
  │       │         └─ Client 改為依賴抽象，而非具體類別
  │       │
  │       └─ 否 → 目前不適合萃取（Client 依賴具體細節）
```

### 萃取時的類別圖變化

**萃取前：**
```
Client ──→ ConcreteClass
```

**萃取後：**
```
Client ──→ <<interface>> AbstractContract
                △
                │
          ConcreteClass
```

- Client 依賴抽象介面，不再直接依賴具體類別
- 符合「依賴反轉原則」：高層模組不依賴低層模組，兩者都依賴抽象

> **注意：** 萃取的完整 SOP（依賴反轉制重構三步驟）屬於設計模式層級的技法，將在後續的設計模式 Prompt 中詳述。本階段只需識別可能的萃取候選，不需強制套用。

---

## 執行流程

### 第一步：接收與初始化

1. 讀取用戶提供的需求故事（.md 檔案）。
2. 讀取既有的 `.drawio` 類別圖（`${CLASS_DIAGRAM_FILE}`）。
3. 列出所有類別、屬性、操作、關聯關係。

### 第二步：封裝精煉

逐一檢視每個類別：

1. 將所有**尚未標記可見度的屬性**預設為 Private（`-`）。
2. 檢查是否有其他類別需要存取某屬性：
   - 若是 → 新增查詢操作（`+`），屬性維持 Private。
   - 若否 → 維持 Private，不需額外操作。
3. 檢查子類別是否需要直接存取父類別屬性：
   - 若是且有充分理由 → 升級為 Protected（`#`）。
4. 檢視操作的可見度：
   - 有外部 Client 呼叫 → Public（`+`）
   - 只有自己內部使用 → Private（`-`）
   - 只有子類別呼叫 → Protected（`#`）

### 第三步：解耦精煉

1. **雙向關聯檢查**：逐一檢視所有雙向關聯，判斷是否有「狀態雙向同步」需求。無 → 轉為單向。
2. **朋友的朋友檢查**：檢視循序圖或需求中的互動，找出多層存取。有 → 新增委派操作。

### 第四步：萃取候選識別

1. 檢視所有具有子類別的類別，標記是否有多型成分。
2. 識別 Client 是否只依賴共通的行為契約。
3. 標記萃取候選（本階段只標記，不強制執行）。

### 第五步：展示精煉結果

```
【OOD 階段二精煉結果】

一、封裝精煉：
  屬性可見度調整：
  - <ClassName>.<attrName>: public → private（原因：<reason>）
  - ...
  新增查詢操作：
  - <ClassName>: + <operationName>(<params>): <returnType>
  - ...
  操作可見度調整：
  - <ClassName>.<opName>: → private（原因：只有內部使用）
  - ...

二、解耦精煉：
  雙向 → 單向：
  - <ClassA> ↔ <ClassB> → <ClassA> → <ClassB>（原因：無狀態雙向同步需求）
  - ...
  委派操作（消除朋友的朋友）：
  - <ClassA> 新增 <operationName>()，內部委派 <ClassB>.<opName>()
  - ...

三、萃取候選（標記）：
  - <ConcreteClass> → 可能萃取為 <<interface>> <InterfaceName>
    依據：<reason>
  - ...

以上精煉是否正確？如需調整請指出。
```

### 第六步：更新 drawio 類別圖

確認後，更新 `${CLASS_DIAGRAM_FILE}`：

1. 在屬性名稱前加上可見度符號（`-`、`#`、`+`）
2. 在操作名稱前加上可見度符號
3. 調整關聯方向（雙向 → 單向）
4. 新增委派操作
5. 如有萃取，新增介面或抽象類別

---

## drawio 輸出格式

### 可見度在屬性與操作中的表示

在 drawio 中，可見度直接寫在名稱前面：

```xml
<!-- 屬性區（含可見度） -->
<mxCell id="attrs-{id}" value="- 手牌: 牌[]&#xa;- 分數: int&#xa;# 名稱: string"
  style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;"
  vertex="1" parent="class-{id}">
  <mxGeometry y="26" width="{width}" height="{attr_height}" as="geometry" />
</mxCell>

<!-- 操作區（含可見度） -->
<mxCell id="ops-{id}" value="+ 取得手牌(index: int): 牌&#xa;- 計算分數(): int&#xa;+ 開始遊戲(): void"
  style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;"
  vertex="1" parent="class-{id}">
  <mxGeometry y="{ops_y}" width="{width}" height="{ops_height}" as="geometry" />
</mxCell>
```

### 單向關聯的 drawio 表示

```xml
<!-- 單向關聯：A → B（有箭頭） -->
<mxCell id="assoc-{id}" value=""
  style="endArrow=open;html=1;endSize=12;startArrow=none;startSize=14;startFill=0;edgeStyle=orthogonalEdgeStyle;rounded=1;endFill=0;"
  edge="1" source="class-{sourceId}" target="class-{targetId}" parent="1">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
```

### 介面 / 抽象類別的 drawio 表示

```xml
<!-- 介面 -->
<mxCell id="interface-{id}" value="&lt;&lt;interface&gt;&gt;&#xa;{InterfaceName}"
  style="swimlane;fontStyle=3;align=center;startSize=40;html=1;whiteSpace=wrap;"
  vertex="1" parent="1">
  <mxGeometry x="{x}" y="{y}" width="{width}" height="{height}" as="geometry" />
</mxCell>

<!-- 實現關係（虛線三角箭頭） -->
<mxCell id="realize-{id}" value=""
  style="endArrow=block;dashed=1;endFill=0;html=1;edgeStyle=orthogonalEdgeStyle;rounded=1;"
  edge="1" source="class-{concreteId}" target="interface-{id}" parent="1">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
```

---

## 常見陷阱

### 陷阱一：屬性設為 Public 等於歡迎耦合

| 錯誤 | 正確 |
|------|------|
| 直接把屬性設為 public 方便存取 | 屬性一律 private，需要時提供查詢操作 |

**規則：不要為了方便而犧牲封裝。你的同事（或未來的你）一定會誤用公開的屬性。**

### 陷阱二：暴露內部資料結構

| 錯誤 | 正確 |
|------|------|
| `player.手牌[0]`（直接操作陣列） | `player.取得手牌(0)`（透過操作存取） |

**規則：外部不應知道你用什麼資料結構。操作只暴露「契約」，不暴露「實作」。**

### 陷阱三：所有雙向關聯都改成單向

| 錯誤 | 正確 |
|------|------|
| 不顧狀態同步需求，強制改為單向 | 有狀態雙向同步需求時，維持雙向關聯 |

**規則：解耦不是盲目地砍關聯。有合理的耦合理由時，耦合是正確的。**

### 陷阱四：多層點運算子不自知

| 錯誤 | 正確 |
|------|------|
| `a.b.c.d.doSomething()` | 在 `a.b` 上新增委派操作 |

**規則：過多的「.」就是在跟陌生人說話。每多一個「.」就多一份耦合。**

---

## 核心約束

1. **封裝為先**：屬性預設 Private，有需求才開放，且透過操作而非直接存取。
2. **解耦有度**：不盲目砍掉所有雙向關聯，狀態雙向同步是合理的耦合理由。
3. **萃取保守**：本階段只標記候選，不強制套用。完整萃取屬於設計模式層級。
4. **嚴格遵守需求**：不因精煉而改變類別的業務職責。
5. **drawio 格式正確**：輸出的 .drawio 檔案必須是合法 XML。

---

## 完成條件

1. 所有屬性皆已標記可見度（預設 Private）。
2. 所有操作皆已標記可見度。
3. 不必要的雙向關聯已轉為單向。
4. 多層存取（朋友的朋友）已透過委派操作消除。
5. 萃取候選已識別並標記。
6. 用戶已確認精煉結果。
7. `${CLASS_DIAGRAM_FILE}` 已更新。

```
OOD 階段二已完成：
- ${CLASS_DIAGRAM_FILE}（封裝：X 個屬性設為 private、Y 個查詢操作新增；解耦：Z 條關聯方向調整；萃取候選：W 個）

可進入下一階段：設計模式（識別衝突約束，套用 GoF 設計模式）。
```
