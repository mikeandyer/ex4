---
name: ood-sequence-diagram
description: 根據 OOD 階段一所梳理的主流程，繪製循序圖（Sequence Diagram），產出可用 drawio 桌面版開啟的 .drawio 循序圖檔案。
args:
  OUTPUT_DIR: specs/uml
  CLASS_DIAGRAM_FILE: ${OUTPUT_DIR}/class-diagram.drawio
  OUTPUT_FILE: ${OUTPUT_DIR}/sequence-diagram.drawio
input: 需求故事（.md 檔案）+ 既有的 .drawio 類別圖（來自 06-ood-stage1 的產出）+ 主流程清單
output: ${OUTPUT_FILE}
---

# 循序圖（OOD — 物件導向設計）

---

## 核心概念

循序圖（Sequence Diagram）是一種**行為模型**，用來描述物件之間在某個流程中的互動順序。

### 為什麼需要循序圖？

類別圖（結構模型）只能讓你看見**點和線**——哪些概念存在、它們之間有什麼關係。但類別之間的互動，光靠類別圖是看不清楚的。

循序圖在類別圖之上加入**時間的維度**：
- 從上到下是時間軸——越上面越早發生，越下面越晚發生
- 每個物件佔據一條垂直的**生命線（Lifeline）**
- 物件之間透過**訊息（Message）** 進行互動
- 透過模擬互動過程，自然發現那些原本沒想到的操作

### 循序圖的目標

> 「循序圖的重點放在類別之間，為了完成主流程，該有的互動梳理上——而不是程式的細節。」

---

## 循序圖元素

### 1. 生命線（Lifeline）

每個參與流程的物件佔據一條生命線。

**物件表示法：**

| 格式 | 說明 | 使用時機 |
|------|------|---------|
| `:ClassName` | 匿名物件 | 該類別在圖中只有一個物件 |
| `objectName:ClassName` | 具名物件 | 同一類別有多個物件需要區分 |

**範例：** `:象棋遊戲`、`:牌堆`、`player1:玩家`

### 2. 活化框（Activation Box）

長方形符號，代表物件的**工作時間**——物件什麼時候在工作。

- 當物件被呼叫操作時，活化框開始（從上往下長）
- 當物件完成工作、交還控制權時，活化框結束

### 3. 訊息（Message）— 實線箭頭

從一個物件指向另一個物件的**實線箭頭**，代表呼叫對方的操作。

**格式：**
```
操作名稱(參數)
```

**呼叫者 = Client：** 發出呼叫的物件被稱為該操作的 Client。

### 4. 回傳（Return）— 虛線箭頭

**虛線箭頭**從被呼叫者指回呼叫者，代表操作結束，把控制權交還。

**格式：**
```
回傳值變數 = 回傳值
```

可以將回傳值設定到一個有名字的變數中，供後續步驟使用。例如：
- `新牌 = 抽牌()` — 把抽到的牌設定到「新牌」變數
- `move = 做出決策()` — 把決策設定到「move」變數

### 5. 自我呼叫（Self-Call）

物件呼叫自己的操作時，箭頭從自己指向自己，形成一個突出的槽狀結構。

**使用時機：** 當你想強調某個物件在流程中要做的一件內部事情時：
- 遊戲開始時的「擺好 32 枚棋子」
- 遊戲結束時的「印出勝利者」
- 結算階段的「計算分數」

### 6. 組合片段（Combined Fragment）

用大框框包圍一段互動，表達控制流程結構。

| 運算子 | 意義 | 對應程式結構 | 範例 |
|--------|------|-------------|------|
| `loop` | 反覆執行 | while / for loop | `loop [直到牌發完]` |
| `alt` | 條件分支（多選一） | if / else if / else | `alt [棋子存在]` / `[棋子不存在]` |
| `opt` | 可選執行（有或無） | if（無 else） | `opt [有找到棋子]` |

**畫法：**
- 用一個大框框框起要反覆執行（或條件執行）的範圍
- 左上角標示運算子名稱（loop / alt / opt）
- 條件寫在方括號中，用自然語言簡單表達即可

### 7. 防護條件（Guard）

在單一訊息上加上條件前提，表示「只有在這個條件成立時才會呼叫」。

**格式：** 在訊息前加上 `[條件]`

**範例：** `[有找到棋子] 移動(to_row, to_col)`

---

## 循序圖繪製 SOP

### 觸發時機

當你完成 OOD 階段一的主流程梳理後，為每個主流程建立循序圖。

### SOP 流程

```
選定一個主流程
  │
  ├─ 第一步：選定參與物件
  │   └─ 從類別圖中選出參與此流程的類別
  │       └─ 為每個類別建立一條生命線
  │
  ├─ 第二步：找到觸發點
  │   └─ 誰啟動了這個流程？（Client）
  │       └─ Client 呼叫起始操作 → 被呼叫者活化框開始
  │
  ├─ 第三步：按時間順序追蹤互動
  │   │
  │   ├─ 每一步問：「接下來要做什麼？」
  │   │   ├─ 需要其他物件協助 → 畫訊息箭頭（呼叫操作）
  │   │   ├─ 物件自己的內部工作 → 畫自我呼叫
  │   │   └─ 步驟完成 → 畫回傳箭頭（交還控制權）
  │   │
  │   ├─ 有重複？ → 用 loop 組合片段包圍
  │   ├─ 有條件分支？ → 用 alt / opt 組合片段包圍
  │   └─ 有前提條件？ → 在訊息上加 guard
  │
  ├─ 第四步：發現遺漏操作
  │   └─ 如果模擬過程中需要一個尚未存在的操作
  │       └─ 立刻回到類別圖宣告新操作（含參數與回傳型別）
  │       └─ 如果需要新的類別（如「決策」）也立刻建立
  │
  └─ 第五步：結束流程
      └─ 最後一個操作完成 → 控制權交還給 Client
```

---

## 範例：撲克牌遊戲的「開始遊戲」循序圖

### 需求摘要

遊戲開始後：先洗牌，然後發牌給所有玩家（52 張牌輪流發給 4 位玩家），接著 13 個回合中每位玩家輪流出牌，最後印出分數最多的勝利者。

### 參與物件

`:遊戲`、`:牌堆`、`:玩家`

### 互動流程

```
Client → :遊戲.開始遊戲()
  :遊戲 → :牌堆.洗牌()
    :牌堆 → return（洗牌完成）
  loop [直到牌發完]
    :遊戲 → :牌堆.抽牌()
      :牌堆 → return 新牌
    :遊戲 → :玩家.加入手牌(新牌)
      :玩家 → return
  end loop
  loop [13 回合]
    loop [每位玩家]
      :遊戲 → :玩家.出牌()
        :玩家 → return 牌
    end loop
  end loop
  :遊戲 → :遊戲.印出勝利者()  （自我呼叫）
:遊戲 → return（遊戲結束）
```

### 新發現的操作

- 玩家：`+ 加入手牌(牌: 牌): void`（OOA 時未捕捉到）

---

## 範例：象棋遊戲的「開始遊戲」循序圖

### 參與物件

`:象棋遊戲`、`:棋子`、`:玩家`

### 互動流程

```
Client → :象棋遊戲.開始遊戲()
  :象棋遊戲 → :象棋遊戲.擺好32枚棋子()  （自我呼叫）
  loop [直到有人被將死]
    :象棋遊戲 → :玩家.做出下棋決策()
      :玩家 → return move: 決策
    :象棋遊戲 → :象棋遊戲.取得該位置棋子(move.row, move.col)
      → return piece: 棋子 [0..1]
    [有找到棋子] :象棋遊戲 → :棋子.移動(move.to_row, move.to_col)
      :棋子 → return
  end loop
  :象棋遊戲 → :象棋遊戲.印出勝利者()
:象棋遊戲 → return
```

### 新發現的操作與類別

- 象棋遊戲：`+ 開始遊戲(): void`
- 象棋遊戲：`+ 取得該位置棋子(row: int, col: int): 棋子 [0..1]`
- 象棋遊戲：`- 擺好32枚棋子(): void`（私有操作）
- 象棋遊戲：`- 印出勝利者(): void`（私有操作）
- 玩家：`+ 做出下棋決策(): 決策`
- 棋子：`+ 移動(to_row: int, to_col: int): void`
- **新類別「決策」**：`row: int`, `col: int`, `to_row: int`, `to_col: int`

---

## 執行流程

### 第一步：接收與初始化

1. 詢問用戶輸出檔案路徑（預設 `${OUTPUT_DIR}`）。
2. 讀取用戶提供的需求故事（.md 檔案）。
3. 讀取既有的 `.drawio` 類別圖（`${CLASS_DIAGRAM_FILE}`）。
4. 確認要繪製哪些主流程的循序圖。

### 第二步：繪製循序圖

依照 SOP，為每個主流程繪製循序圖：

1. 選定參與物件
2. 按時間順序追蹤互動
3. 使用組合片段表達控制流程
4. 記錄所有新發現的操作

### 第三步：展示繪製結果

以文字描述循序圖的互動流程，請用戶確認。

### 第四步：產出 drawio 循序圖

確認後，生成 `.drawio` 格式的循序圖檔案，輸出至 `${OUTPUT_FILE}`。

### 第五步：同步更新類別圖

將所有新發現的操作同步更新到 `${CLASS_DIAGRAM_FILE}` 中。

---

## drawio 輸出格式

### 循序圖的 drawio XML 結構

```xml
<?xml version="1.0" encoding="UTF-8"?>
<mxfile host="Claude" modified="2026-01-01T00:00:00.000Z" agent="Claude" version="1.0">
  <diagram name="Sequence Diagram - {FlowName}" id="seq-diagram-1">
    <mxGraphModel dx="1200" dy="800" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1169" pageHeight="827" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />

        <!-- ===== 生命線（Lifeline） ===== -->
        <mxCell id="lifeline-{id}" value=":ClassName"
          style="shape=umlLifeline;perimeter=lifelinePerimeter;whiteSpace=wrap;html=1;container=1;collapsible=0;recursiveResize=0;outlineConnect=0;portConstraint=eastwest;newEdgeStyle={&quot;edgeStyle&quot;:&quot;elbowEdgeStyle&quot;,&quot;elbow&quot;:&quot;vertical&quot;,&quot;curved&quot;:0,&quot;rounded&quot;:1};fontStyle=1;"
          vertex="1" parent="1">
          <mxGeometry x="{x}" y="40" width="120" height="{lifeline_height}" as="geometry" />
        </mxCell>

        <!-- ===== 活化框（Activation Box） ===== -->
        <mxCell id="activation-{id}" value=""
          style="html=1;points=[[0,0,0,0,5],[0,1,0,0,-5],[1,0,0,0,5],[1,1,0,0,-5]];perimeter=orthogonalPerimeter;outlineConnect=0;targetShapes=umlLifeline;portConstraint=eastwest;newEdgeStyle={&quot;edgeStyle&quot;:&quot;elbowEdgeStyle&quot;,&quot;elbow&quot;:&quot;vertical&quot;,&quot;curved&quot;:0,&quot;rounded&quot;:1};"
          vertex="1" parent="lifeline-{id}">
          <mxGeometry x="47.5" y="{activation_y}" width="25" height="{activation_height}" as="geometry" />
        </mxCell>

        <!-- ===== 訊息（Message）— 實線箭頭 ===== -->
        <mxCell id="msg-{id}" value="operationName(args)"
          style="html=1;verticalAlign=bottom;endArrow=block;curved=0;rounded=1;"
          edge="1" source="activation-{source_id}" target="activation-{target_id}" parent="1">
          <mxGeometry relative="1" as="geometry">
            <mxPoint y="{msg_y}" as="offset" />
          </mxGeometry>
        </mxCell>

        <!-- ===== 回傳（Return）— 虛線箭頭 ===== -->
        <mxCell id="return-{id}" value="returnValue"
          style="html=1;verticalAlign=bottom;endArrow=open;dashed=1;endSize=8;curved=0;rounded=1;"
          edge="1" source="activation-{source_id}" target="activation-{target_id}" parent="1">
          <mxGeometry relative="1" as="geometry">
            <mxPoint y="{return_y}" as="offset" />
          </mxGeometry>
        </mxCell>

        <!-- ===== 自我呼叫（Self-Call） ===== -->
        <!-- 使用疊加的活化框 + 自指訊息 -->
        <mxCell id="self-activation-{id}" value=""
          style="html=1;points=[[0,0,0,0,5],[0,1,0,0,-5],[1,0,0,0,5],[1,1,0,0,-5]];perimeter=orthogonalPerimeter;outlineConnect=0;targetShapes=umlLifeline;portConstraint=eastwest;"
          vertex="1" parent="lifeline-{id}">
          <mxGeometry x="57.5" y="{self_y}" width="25" height="30" as="geometry" />
        </mxCell>
        <mxCell id="self-msg-{id}" value="selfOperation()"
          style="html=1;verticalAlign=bottom;endArrow=block;curved=0;rounded=1;entryX=1;entryY=0;exitX=1;exitY=0.1;"
          edge="1" source="activation-{id}" target="self-activation-{id}" parent="1">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>

        <!-- ===== 組合片段（Combined Fragment） ===== -->
        <mxCell id="fragment-{id}" value="loop"
          style="shape=umlFrame;whiteSpace=wrap;html=1;width=50;height=20;boundedLbl=1;pointerEvents=0;"
          vertex="1" parent="1">
          <mxGeometry x="{frag_x}" y="{frag_y}" width="{frag_width}" height="{frag_height}" as="geometry" />
        </mxCell>
        <!-- Guard 條件標籤 -->
        <mxCell id="fragment-guard-{id}" value="[condition]"
          style="text;html=1;align=left;verticalAlign=top;spacingLeft=8;"
          vertex="1" parent="1">
          <mxGeometry x="{frag_x + 10}" y="{frag_y + 20}" width="{frag_width - 20}" height="20" as="geometry" />
        </mxCell>

      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

### 排版規則

| 元素 | 規則 |
|------|------|
| 生命線間距 | 至少 160px（水平） |
| 生命線寬度 | 120px |
| 活化框寬度 | 25px，置中於生命線 |
| 訊息間距 | 每個訊息之間至少 40px（垂直） |
| 自我呼叫突出 | 活化框向右偏移 10px |
| 組合片段 | 水平涵蓋所有參與的生命線，垂直涵蓋所有被包圍的訊息 |
| 起始座標 | 生命線 y=40，第一個訊息 y=120 |

### 生命線高度計算

生命線高度 = 80（頭部）+ (訊息數 × 50) + (組合片段數 × 30) + 60（底部留白）

---

## 常見陷阱

### 陷阱一：在循序圖中寫程式

| 錯誤 | 正確 |
|------|------|
| 展開所有演算法細節、每個 if/else | 只表達**重要的互動**，抓 60% 完整度 |

**規則：如果你都要寫程式了，你還不如直接開 IDE 來寫。循序圖的目的是讓腦袋動起來，不是讓編譯器動起來。**

### 陷阱二：追求排版完美

| 錯誤 | 正確 |
|------|------|
| 花大量時間對齊每個箭頭 | 思考清楚就行，排版不是重點 |

**規則：你會一直改這些模型，完美主義只會讓人犯下拖延症。**

### 陷阱三：忘記回到類別圖宣告新操作

| 錯誤 | 正確 |
|------|------|
| 在循序圖中畫了新操作，但類別圖沒更新 | **發現新操作 → 立刻回到類別圖宣告** |

**規則：兩個模型要保持一致性。循序圖中的每個操作，都必須在類別圖中有對應的宣告。**

### 陷阱四：用多個物件表達本可簡化的互動

| 錯誤 | 正確 |
|------|------|
| 開出 4 個玩家物件來表達「輪流出牌」 | 用 1 個玩家物件 + loop 組合片段簡化表達 |

**規則：循序圖不需要展開所有物件，用 loop 搭配一個代表性物件即可表達重複性互動。**

---

## 核心約束

1. **聚焦互動，而非細節**：循序圖的重點是物件之間為了完成主流程該有的互動，而非程式的實作細節。
2. **60% 完整度**：只要確保流程可以跑起來就好，不要追求面面俱到。
3. **即時迭代**：發現遺漏操作立刻回到類別圖宣告。
4. **嚴格遵守需求**：不添加需求中未提及的流程。
5. **兩個模型一致**：循序圖中的每個操作都必須在類別圖中有宣告。
6. **drawio 格式正確**：輸出的 .drawio 檔案必須是合法 XML，可直接用 drawio 桌面版開啟。

---

## 完成條件

1. 所有指定的主流程皆已繪製循序圖。
2. 每個循序圖的互動梳理完整（60% 完整度以上）。
3. 所有新發現的操作皆已同步到類別圖中。
4. 用戶已確認循序圖內容。
5. `${OUTPUT_FILE}` 已輸出。
6. `${CLASS_DIAGRAM_FILE}` 已同步更新。

```
循序圖繪製已完成：
- ${OUTPUT_FILE}（N 個主流程循序圖）
- ${CLASS_DIAGRAM_FILE}（已同步更新，新增 X 個操作）

OOD 階段一「先求跑」全部完成。可進入下一階段：設計精煉（封裝、解耦、萃取）。
```
