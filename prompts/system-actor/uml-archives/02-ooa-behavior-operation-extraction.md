---
name: ooa-behavior-operation-extraction
description: 從需求故事中萃取類別的職責、行為、互動與操作，更新既有的 .drawio 類別圖，為每個類別加上操作（Operation）。
args:
  OUTPUT_DIR: specs/uml
  OUTPUT_FILE: ${OUTPUT_DIR}/class-diagram.drawio
input: 需求故事（.md 檔案）+ 既有的 .drawio 類別圖（來自點的萃取01-ooa-point-extraction）
output: ${OUTPUT_FILE}（更新後）
---

# 萃取行為及操作（OOA — 物件導向分析）

---

## 前置條件

本流程的輸入是「點的萃取」的產出——一份已包含類別與屬性的 `.drawio` 類別圖。在此基礎上，我們要為這些類別加上操作（Operation）。

---

## 核心概念

上個階段我們關注的是「需求中的主角有哪些」（類別與屬性）。現在我們要關注的是「主角們到底都在做些什麼」。

### 四個專有名詞

#### 職責（Responsibility）— What
高階描述，說明實體的定義是什麼、它負責做哪一類事情、它和其他實體之間的關係是什麼。

- 職責是 **what**（做什麼）
- 不涉及具體的程式步驟
- 以補充說明的形式寫在類別旁邊

**範例：**
> 課程平台的職責是「能夠提供最能落地的思路訓練」。

#### 行為（Behavior）— How
具體的程式行為，描述一系列需要用程式碼來正確實作的步驟或規則。

- 行為是 **how**（怎麼做）
- 行為比職責更具體
- 以便條紙的形式捕捉在類別旁邊

**範例：**
> 「學生提交作業後，平台必須自動計算學生的經驗值」— 這是一個具體的步驟規則，所以是行為。

#### 互動（Interaction）
行為的某一部分中，實體需要與其他實體合作才能履行職責。互動是操作的來源。

- 互動是行為的子集
- 互動必然涉及兩個以上的實體
- **操作源自於互動**（這是最重要的原則）

**範例：**
> 「人在計算機上一次輸入一個數字」— 這是人與計算機之間的互動。

#### 操作（Operation）
類別對外提供的能力，因為有其他實體仰賴自己的某項能力，所以必須提供操作讓對方呼叫。

- 操作對應程式中的方法（method）或函數（function）
- 操作一定是從互動中萃取出來的
- 類別提供操作，是因為有人要用

**範例：**
> 從「人按下計算機的 0~9 按鈕」這個互動中，萃取出計算機的操作：`pressDigit(digit: int): void`

---

## 操作格式

```
operationName(parameter1: Type1, parameter2: Type2): ReturnType
```

| 組成部分 | 說明 | 範例 |
|---------|------|------|
| 名稱 | 操作名稱（動詞開頭） | `move`、`calculateScore`、`pressDigit` |
| 參數 | 呼叫此操作所需的輸入（0 到多個） | `(digit: int)`、`(student: Student, book: Book)` |
| 回傳型別 | 操作執行後的產出 | `: int`、`: void`、`: boolean` |

**範例：**
- `pressDigit(digit: int): void` — 按下數字按鈕
- `pressOperator(op: string): void` — 按下運算子
- `pressEquals(): int` — 按下等於，回傳計算結果
- `teach(student: Student, book: Book): int` — 教學，回傳成績

---

## 萃取行為及操作 SOP

### 四步驟流程圖

```
需求故事一句一句閱讀
  │
  ├─ 步驟一：區分職責與行為
  │   │
  │   ├─ 這句話是高階描述（what）？
  │   │   └─ 是 → 「職責」→ 寫在目標類別旁作為補充說明
  │   │
  │   └─ 這句話是具體步驟/規則（how）？
  │       └─ 是 → 「行為」→ 進入步驟二
  │
  ├─ 步驟二：從行為中辨識互動
  │   │
  │   ├─ 這個行為中，哪個實體需要和另一個實體合作？
  │   │   └─ 找到互動 → 進入步驟三
  │   │
  │   └─ 無互動（純粹內部邏輯）
  │       └─ 以便條紙記錄行為，暫不萃取操作
  │
  ├─ 步驟三：從互動萃取操作
  │   │
  │   ├─ 被互動的實體需要提供什麼能力？
  │   │   └─ 開出對應的操作（operation）
  │   │
  │   └─ 操作歸屬於「被呼叫方」的類別
  │       （誰被用到，操作就放在誰身上）
  │
  └─ 步驟四：補充操作的行為描述
      │
      └─ 為每個操作描述其具體的行為細節
          （此操作被呼叫後會做什麼事）
```

### 關鍵原則

1. **操作源自於互動**：不要憑空開操作，必須先找到互動。
2. **操作放在被呼叫方**：A 要用 B 的能力 → 操作放在 B 身上。
3. **一句一句讀需求**：不要跳過任何句子，逐句判斷。
4. **關注點分離**：此階段只做分析，不要想程式碼怎麼實作。
5. **同類行為歸在一起**：多個同類具體行為可以歸納到同一個行為便條紙中。

---

## 常見陷阱

### 陷阱一：憑空開操作

| 錯誤 | 正確 |
|------|------|
| 直覺認為「計算機應該有 add()」就直接開 | 先從互動「人按下加號按鈕」中萃取出 `pressOperator(op: string)` |

**規則：沒有互動就沒有操作。操作一定是因為有人要用才存在。**

### 陷阱二：操作放錯類別

| 錯誤 | 正確 |
|------|------|
| 「人按計算機按鈕」→ 操作放在人身上 | 操作放在計算機身上（計算機是被呼叫方） |

**規則：誰被用到，操作就在誰身上。A 用 B 的能力 → 操作在 B。**

### 陷阱三：混淆職責與行為

| 詞彙 | 分類 | 判斷依據 |
|------|------|----------|
| 「每一種棋子的走法不同」 | **職責** | 高階描述，沒有具體步驟 |
| 「將只能在九宮格內水平或垂直移動一格」 | **行為** | 具體的步驟規則 |

**規則：看不到具體步驟/規則 → 職責。看得到怎麼做 → 行為。**

---

## 執行流程

### 第一步：讀取既有類別圖

讀取點的萃取產出的 `${OUTPUT_FILE}`，了解目前已有的類別與屬性。

### 第二步：逐句掃描需求故事

一句一句閱讀需求故事，對每一句執行四步驟 SOP。

### 第三步：展示萃取結果

```
【行為及操作萃取結果】

職責（共 X 個）：
- <ClassName>：<responsibility description>

操作（共 Y 個）：
- <ClassName>
  - <operationName>(<params>): <returnType>
    ← 來源互動：<interaction description>

行為便條紙（共 Z 個）：
- <ClassName>：<behavior description>

以上萃取是否正確？如需調整請指出。
```

### 第四步：更新 drawio 類別圖

確認後，更新 `${OUTPUT_FILE}`，為類別加上操作區。

---

## drawio 輸出格式

### 含操作的 UML Class 結構

每個有操作的類別使用三段式結構：類別名稱、屬性區、操作區。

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
<mxCell id="ops-{id}" value="{op1}({params}): {returnType}&#xa;{op2}(): {returnType}"
  style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;"
  vertex="1" parent="class-{id}">
  <mxGeometry y="{ops_y}" width="{width}" height="{ops_height}" as="geometry" />
</mxCell>
```

### 排版規則

- 屬性區高度：26px（起始）+ 每個屬性 20px
- 分隔線高度：8px
- 操作區高度：每個操作 20px
- 類別總高度：26 + 屬性區高度 + 8 + 操作區高度
- 若類別無操作，則不加分隔線和操作區（保持原樣）

### 完整範例（計算機）

```xml
<mxCell id="class-1" value="計算機" style="swimlane;fontStyle=1;align=center;startSize=26;html=1;whiteSpace=wrap;" vertex="1" parent="1">
  <mxGeometry x="40" y="40" width="240" height="154" as="geometry" />
</mxCell>
<mxCell id="attrs-1" value="輸入數字: string&#xa;當前運算值: int" style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;" vertex="1" parent="class-1">
  <mxGeometry y="26" width="240" height="40" as="geometry" />
</mxCell>
<mxCell id="sep-1" value="" style="line;strokeWidth=1;fillColor=none;align=left;verticalAlign=middle;spacingTop=-1;spacingLeft=3;spacingRight=10;rotatable=0;labelPosition=left;points=[];portConstraint=eastwest;strokeColor=inherit;html=1;" vertex="1" parent="class-1">
  <mxGeometry y="66" width="240" height="8" as="geometry" />
</mxCell>
<mxCell id="ops-1" value="pressDigit(digit: int): void&#xa;pressOperator(op: string): void&#xa;pressEquals(): int" style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;" vertex="1" parent="class-1">
  <mxGeometry y="74" width="240" height="80" as="geometry" />
</mxCell>
```

---

## 核心約束

1. **操作源自於互動**：每個操作都必須有對應的互動來源，不可憑空開操作。
2. **操作放在被呼叫方**：誰被用到，操作就放在誰身上。
3. **逐句分析**：需求故事必須一句一句讀，不可跳過。
4. **關注點分離**：此階段只做分析萃取，不思考程式實作。
5. **嚴格遵守用戶需求**：不添加、不假設、不推測任何需求中未說明的操作。
6. **drawio 格式正確**：輸出的 .drawio 檔案必須是合法 XML。

---

## 完成條件

1. 需求故事中所有句子皆已處理（區分為職責、行為，或明確排除）。
2. 所有互動皆已萃取為操作。
3. 每個操作都有正確的參數與回傳型別。
4. 操作歸屬於正確的類別（被呼叫方）。
5. 用戶已確認萃取結果。
6. `.drawio` 檔案已更新至 `${OUTPUT_FILE}`。

```
萃取行為及操作已完成：
- ${OUTPUT_FILE}（X 個類別, Y 個操作）

可進入下一階段：線的萃取，或其他 OOA 流程。
```
