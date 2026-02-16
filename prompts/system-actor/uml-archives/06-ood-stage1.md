---
name: ood-stage1
description: 將 OOA 領域模型加工成好實作的設計藍圖——透過結構模型（類別圖）與行為模型（循序圖）的高速迭代，梳理主流程、發現遺漏操作，產出可按圖施工的類別圖。
args:
  OUTPUT_DIR: specs/uml
  CLASS_DIAGRAM_FILE: ${OUTPUT_DIR}/class-diagram.drawio
input: 需求故事（.md 檔案）+ 既有的 .drawio 類別圖（來自 OOA 全部階段，05-ooa-association-class 的產出）
output: ${CLASS_DIAGRAM_FILE}（更新後，含新發現的操作與精煉後的結構）
---

# OOD 階段一：結構與行為模型的高速迭代

---

## 核心理念

### OOD 的目標

把你在 OOA 階段所建出的**領域模型**，加工成**好實作**以及**好維護**的**設計藍圖**。

- **領域模型**（OOA 產出）：萃取了實體、屬性、關聯、職責，但類別之間的互動只有初步掌握。
- **設計藍圖**（OOD 產出）：充分考慮實作細節，按圖施工就能寫出可以跑且正確的程式碼。

### 好實作 vs 好維護

| 目標 | 意義 | 工具 |
|------|------|------|
| 好實作 | 按圖施工就能寫出可以跑且正確的程式碼 | **循序圖**（行為模型）——梳理控制流程與類別互動 |
| 好維護 | 好讀、好改、好擴充 | 設計模式、設計原則（本 Prompt 不涵蓋） |

### Make it Work, then Make it Great

OOD 分兩個環節：

1. **先求跑**（本 Prompt 的範疇）：透過循序圖梳理主流程，讓所有類別各司其職，精準實現需求。
2. **再求好**（後續 Prompt）：封裝、解耦、萃取、設計模式。

---

## 兩個模型的角色

### 結構模型（Structure Model）= 類別圖

你在 OOA 階段已經建好的類別圖。它表達了：
- 需求中重要的概念有哪些（點）
- 職責如何分配給不同的實體
- 各種驗證規則與約束

**但它看不清楚的是**：類別之間的互動——誰呼叫誰、流程怎麼走。

### 行為模型（Behavioural Model）= 循序圖

在類別圖之上加入**時間的維度**，直接模擬物件之間的互動：
- 第一步要做什麼？
- 誰呼叫誰的什麼操作？
- 控制權如何傳遞與交還？

**行為模型的功能**：讓你在揣摩互動的過程中，自然發現那些原本沒有想到的操作。

### 迭代共識

結構模型與行為模型**交互迭代**：
- 在循序圖中發現遺漏的操作 → 立刻回到類別圖開出新操作
- 在類別圖中發現結構需要調整 → 回到循序圖驗證互動是否順暢
- 兩個模型求一個**快速的共識**

---

## 顆粒度指引

### 60% 完整度原則

> 「循序圖中，設計的顆粒度由你自己決定。迭代設計的初步目標，只要抓 60% 的完整度就好了。」

**該做的**：
- 表達**重要的互動**
- 確定**職責分配足夠**
- 確保整條流程都能**簡單實作出來**

**不該做的**：
- 在循序圖中展開所有程式細節
- 追求 100% 完整度（那等於在循序圖中寫程式了）
- 把排版弄得非常漂亮（思考才是重點）

### 何時該展開、何時該省略

| 情況 | 做法 |
|------|------|
| 互動涉及多個物件之間的協作 | **展開**——畫出物件之間的呼叫 |
| 行為是單一物件內部的運算細節 | **省略**——相信該物件會做好這件事 |
| 某個步驟涉及新發現的操作 | **強調**——在循序圖中特別標示，並立刻回到類別圖宣告 |
| 重複性操作（如 52 次發牌） | **用 loop 簡化**——不要一一畫出 |

---

## 執行流程

### 第一步：接收與初始化

1. 讀取用戶提供的需求故事（.md 檔案）。
2. 讀取既有的 `.drawio` 類別圖（`${CLASS_DIAGRAM_FILE}`）。
3. 列出類別圖中所有類別、屬性、現有操作、關聯關係。

### 第二步：辨識主流程

從需求故事中找出所有**主要流程**（Main Flow）：

- 主流程是需求中**完整的業務行為**，如「開始遊戲」、「玩家下棋」、「結算分數」。
- 每個主流程都應有明確的**觸發點**（誰啟動了這個流程？）和**結束條件**。

```
【辨識主流程】

主流程共 N 個：
1. <FlowName1> — 觸發：<trigger>、結束：<end condition>
2. <FlowName2> — 觸發：<trigger>、結束：<end condition>
...

以上是否正確？如需調整請指出。
```

### 第三步：逐一梳理主流程

對每個主流程，進行**結構與行為的迭代**：

#### 3.1 選定參與物件

從類別圖中選出參與此流程的類別，在腦中建立它們的物件：
- 物件表示法：`:ClassName`（UML 標準）
- 如果同一類別有多個物件需要區分，使用 `objectName:ClassName`

#### 3.2 模擬互動流程

按照時間順序，一步一步模擬物件之間的互動：

1. **誰啟動了這個流程？** → 找出 Client，呼叫起始操作
2. **接下來該做什麼？** → 該物件需要呼叫哪個物件的哪個操作？
3. **控制權如何流動？** → 呼叫操作 = 交出控制權；操作完成 = 交還控制權
4. **有重複嗎？** → 使用 loop 表達
5. **有條件分支嗎？** → 使用 alt / guard 表達

#### 3.3 發現遺漏操作

在模擬過程中，你會自然發現：
- 某個步驟需要呼叫一個操作，但類別圖中還沒有宣告 → **立刻在類別圖中開出新操作**
- 某個操作需要參數或回傳值，但還沒定義 → **立刻補上簽名**
- 某個流程需要一個新的資料結構（如「決策」） → **立刻在類別圖中建立新類別**

#### 3.4 記錄迭代結果

每完成一個主流程的梳理，記錄：
- 新發現的操作
- 新建立的類別
- 修改的關聯
- 調整的屬性

### 第四步：展示梳理結果

```
【OOD 階段一梳理結果】

梳理主流程共 N 個：

主流程 1: <FlowName>
  參與物件：:ClassA, :ClassB, :ClassC
  互動摘要：
    1. Client → :ClassA.startOperation()
    2. :ClassA → :ClassB.doSomething()
    3. :ClassB → return result
    4. :ClassA → :ClassC.handleResult(result)
    ...
  新發現的操作：
    - ClassA: + startOperation(): void
    - ClassB: + doSomething(): ResultType
    - ClassC: + handleResult(result: ResultType): void
  新建立的類別：
    - ResultType（屬性：field1: type, field2: type）

...（每個主流程）

更新總結：
- 新增操作共 X 個
- 新增類別共 Y 個
- 修改關聯共 Z 條

以上是否正確？如需調整請指出。
```

### 第五步：更新類別圖

確認後，更新 `${CLASS_DIAGRAM_FILE}`：

1. 在對應類別中加入新發現的操作（含參數與回傳值）
2. 加入新建立的類別（含屬性與操作）
3. 更新或新增關聯關係
4. 操作區與屬性區之間用分隔線隔開

---

## drawio 輸出格式

### 操作區的 XML 結構

在既有類別的基礎上，加入操作區。每個類別由三部分組成：

```xml
<!-- 類別框（容器） -->
<mxCell id="class-{id}" value="{ClassName}"
  style="swimlane;fontStyle=1;align=center;startSize=26;html=1;whiteSpace=wrap;"
  vertex="1" parent="1">
  <mxGeometry x="{x}" y="{y}" width="{width}" height="{height}" as="geometry" />
</mxCell>

<!-- 屬性區 -->
<mxCell id="attrs-{id}" value="{attr1}: {type1}&#xa;{attr2}: {type2}"
  style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;"
  vertex="1" parent="class-{id}">
  <mxGeometry y="26" width="{width}" height="{attr_height}" as="geometry" />
</mxCell>

<!-- 分隔線 -->
<mxCell id="sep-{id}" value=""
  style="line;strokeWidth=1;fillColor=none;align=left;verticalAlign=middle;spacingTop=-1;spacingLeft=3;spacingRight=10;rotatable=0;labelPosition=left;points=[];portConstraint=eastwest;strokeColor=inherit;html=1;"
  vertex="1" parent="class-{id}">
  <mxGeometry y="{sep_y}" width="{width}" height="8" as="geometry" />
</mxCell>

<!-- 操作區 -->
<mxCell id="ops-{id}" value="{op1}({params}): {returnType}&#xa;{op2}(): void"
  style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;"
  vertex="1" parent="class-{id}">
  <mxGeometry y="{ops_y}" width="{width}" height="{ops_height}" as="geometry" />
</mxCell>
```

### 高度計算

- 類別名稱區：26px
- 每個屬性：20px
- 分隔線：8px
- 每個操作：20px
- 總高度 = 26 + (屬性數 × 20) + 8 + (操作數 × 20)

### 操作格式

```
操作名稱(參數名: 型別, ...): 回傳型別
```

| 組成部分 | 說明 | 範例 |
|---------|------|------|
| 操作名稱 | 方法名稱 | `開始遊戲`、`移動`、`做出決策` |
| 參數 | 輸入資料 | `(row: int, col: int)` |
| 回傳型別 | 輸出資料型別 | `: void`、`: 棋子`、`: 決策` |

---

## 核心約束

1. **先行為後結構**：不要看著類別圖發呆硬想，一定要透過行為模型（模擬流程）來驅動結構的發現。
2. **60% 完整度**：循序圖只需梳理重要的互動，不需展開程式細節。
3. **立即迭代**：在行為模型中發現遺漏的操作，立刻回到類別圖宣告，不要留到最後。
4. **嚴格遵守需求**：不添加需求中未提及的流程或操作。
5. **操作必須有歸屬**：每個新發現的操作都必須宣告在正確的類別上。
6. **drawio 格式正確**：輸出的 .drawio 檔案必須是合法 XML，可直接用 drawio 桌面版開啟。

---

## 完成條件

1. 所有主要流程皆已梳理完畢。
2. 每個流程中的互動都能確保類別各司其職，按圖施工可以實作。
3. 遺漏的操作皆已在類別圖中宣告（含參數與回傳型別）。
4. 新建立的類別皆已加入類別圖。
5. 用戶已確認梳理結果。
6. `${CLASS_DIAGRAM_FILE}` 已更新。

```
OOD 階段一已完成：
- ${CLASS_DIAGRAM_FILE}（X 個類別, Y 個操作, Z 條關聯）
- 梳理主流程共 N 個

可進入下一階段：建立循序圖（07-ood-sequence-diagram），或進行設計精煉。
```
