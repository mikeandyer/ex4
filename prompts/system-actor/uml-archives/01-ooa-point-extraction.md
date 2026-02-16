---
name: ooa-point-extraction
description: 從需求故事中萃取類別圖的「點」（類別、屬性），產出可用 drawio 桌面版開啟的 .drawio 類別圖檔案。
args:
  OUTPUT_DIR: specs/uml
  OUTPUT_FILE: ${OUTPUT_DIR}/class-diagram.drawio
input: 需求故事（.md 檔案）
output: ${OUTPUT_FILE}
---

# 點的萃取（OOA — 物件導向分析）

---

## 核心概念

本流程基於物件導向分析（OOA）的基本原則：**永遠先從物件開始分析，而非從類別開始。**

就像生物學家先實地勘察發現各種生物，再分門別類寫成百科全書一樣——我們先辨識需求中的物件，再將物件分類成類別。

### 三個專有名詞

#### 實體（Entity）
可以實際存在的物體或數據體。無論是現實中的物體（棋子、棋盤），或是資料庫中的一筆數據（用戶資料、訂單記錄），都是實體。

#### 物件（Object）
已經存在且具有可辨識身份的實體。你可以明確指出「就是這一個」。例如：「這場象棋遊戲中的紅色帥」——你立刻能辨識它的身份。

#### 類別（Class）
抽象的分類名詞，不代表任何已經存在且唯一的實體。例如：聽到「象棋棋子」四個字，你無法辨識出它指的是哪一個棋子——它只是一個分類。

**類別 = 一群物件在屬性和行為上的交集。**

### 屬性（Attribute）
一組用來描述實體特徵的值。屬性不像實體一樣可以實際存在，它只是一種描述。例如：棋子的「顏色」、棋盤的「縱線數量」。

---

## 屬性格式

```
名稱: 型別 [基數] {初始值, 約束}
```

| 組成部分 | 說明 | 範例 |
|---------|------|------|
| 名稱 | 屬性名稱 | `顏色`、`密碼`、`體重` |
| 型別 | 資料型別 | `int`、`string`、`boolean`、`char` |
| 基數（Cardinality） | 擁有幾份此屬性，預設為 1（可省略） | `[3]` 表示 3 份、`[16..23]` 表示 16 到 23 份、`[0..1]` 表示可有可無、`[*]` 表示多個 |
| 初始值 | 屬性的預設值（可選） | `{0}` |
| 約束 | 對屬性的限制條件（可選） | `{0=黑色, 1=紅色}` |

**範例：**
- `顏色: int {0=黑色, 1=紅色}` — 棋子的顏色
- `縱線: int` — 棋盤的縱線數量（預設基數 1）
- `密碼: char [16..23]` — 密碼為 16 至 23 個字元
- `顏色值: int [3]` — RGB 三原色需要 3 個整數

---

## 點的萃取 SOP

### 觸發時機

當你在需求故事中辨識出「具備特定意義的詞彙」時，就啟動此 SOP。

**具備特定意義的詞彙**：為了實現需求，需求提出者所設計的重要概念。如果你不理解這個詞彙的意義，你就難以實現需求。

### SOP 流程圖

```
需求故事中辨識出具備特定意義的詞彙
  │
  ├─ Q1: 這個詞彙是否是一個可實際存在的實體？
  │   │
  │   ├─ 否 → 它是「屬性（Attribute）」
  │   │         → 找出它描述的目標實體（類別）
  │   │         → 將它放在目標類別的屬性區
  │   │         → 標註格式：名稱: 型別 [基數] {約束}
  │   │
  │   └─ 是 → Q2: 它是否只是一個抽象的分類名詞？
  │       │       （不代表任何已存在且唯一的實體）
  │       │
  │       ├─ 是 → 它是「類別（Class）」
  │       │         → 在類別圖中開出一個新的類別
  │       │
  │       └─ 否 → 它是「物件（Object）」
  │                 → 已存在且有可辨識的身份
  │                 → 將它分類到對應的類別中
  │                 → 若尚無對應類別，則建立新類別
  │                 → 類別 = 同類物件的屬性與行為之交集
```

---

## 常見陷阱與邊界案例

以下是依照 SOP 判斷時容易出錯的典型案例。每個案例都展示完整的 SOP 推理過程。

### 陷阱一：獨體陷阱 — 聽起來像分類，但其實是唯一的物件

| 詞彙 | 答案 | SOP 推理 |
|------|------|----------|
| 太陽 | **物件** | Q1：可實際存在的實體？**是**。Q2：抽象分類名詞？**否** — 太陽在宇宙中只有一個，聽到「太陽」你立刻能辨識出它的身份，因此是**存在且唯一的物件**。 |
| 台灣 | **物件** | Q1：可實際存在的實體？**是**。Q2：抽象分類名詞？**否** — 台灣只有一個，存在且唯一，所以是物件。 |

**規則：若該名詞在當前語境下只有唯一一個實例，即使聽起來像通用名稱，仍然是物件。**

### 陷阱二：所有格陷阱 — 「某人的 X」不代表唯一

| 詞彙 | 答案 | SOP 推理 |
|------|------|----------|
| 水球潘的手機 | **類別** | Q1：可實際存在的實體？**是**。Q2：抽象分類名詞？**是** — 水球潘可以擁有多台手機，聽到「水球潘的手機」你無法辨識出是哪一台，因此只是一個分類。 |

**規則：所有格（「某人的」）只限縮了範圍，並不保證唯一性。若仍可能有多個實例，它就是類別。**

### 陷阱三：序數限定詞創造唯一性 — 看起來像分類，但限定詞鎖定了身份

| 詞彙 | 答案 | SOP 推理 |
|------|------|----------|
| 今天早上做的第二件事 | **物件** | Q1：可實際存在的實體？**是** — 它是一件實際發生過的事，不是特徵值。Q2：抽象分類名詞？**否** — 「今天早上」+「第二件」精確鎖定了唯一的一件事，你可以辨識出它的身份。 |

**規則：時間限定詞（「今天早上」）或序數（「第二件」）可以將原本的抽象分類鎖定為唯一物件。**

### 陷阱四：「X 的 Y」句型 — 聚焦核心名詞

| 詞彙 | 答案 | SOP 推理 |
|------|------|----------|
| 店家的地址 | **屬性** | 核心名詞是「地址」，不是「店家」。Q1：地址是可實際存在的實體？**否** — 地址只是描述店家所在位置的一個值，是店家的特徵。因此是屬性，歸屬於「店家」類別。 |
| 事情的優先序 | **屬性** | 核心名詞是「優先序」，不是「事情」。Q1：優先序是可實際存在的實體？**否** — 只是描述事情重要程度的一個值。因此是屬性，歸屬於「事情」類別。 |

**規則：遇到「X 的 Y」句型時，先提取核心名詞 Y 進行 SOP 判斷。X 通常是 Y 所描述的目標實體。**

### 陷阱五：後設層級陷阱 — 概念本身也可以是實體

| 詞彙 | 答案 | SOP 推理 |
|------|------|----------|
| 類別圖中的屬性 | **類別** | Q1：在類別圖這個系統中，「屬性」是可實際存在的實體嗎？**是** — 你可以在類別圖上拉出好幾個屬性，它們確實存在於圖上。Q2：抽象分類名詞？**是** — 聽到「屬性」你無法辨識是哪一個屬性，所以是類別。 |

**規則：不要被日常語義干擾。在特定系統語境下，即使是我們分析工具中的概念（如「屬性」），也要依照 SOP 重新判斷它在該系統中的角色。**

---

## 執行流程

### 第一步：接收與初始化

1. 詢問用戶輸出檔案路徑（預設 `${OUTPUT_DIR}`）。
2. 讀取用戶提供的需求故事（.md 檔案）。

### 第二步：詞彙掃描

逐段閱讀需求故事，標記出所有「具備特定意義的詞彙」。

**判斷標準：**
- 這個詞彙是否是理解需求不可或缺的概念？
- 如果拿掉這個詞彙，需求描述是否會失去意義？
- 這個詞彙是否有特定的領域含義（非日常用語）？

**排除項目：**
- 純粹的動詞描述（如「點擊」、「輸入」）→ 這些是行為，不是點
- 修飾詞（如「快速地」、「自動」）→ 這些是副詞，不是點
- 通用連接詞、介詞

### 第三步：逐一萃取

對每一個標記出的詞彙，依照 SOP 進行萃取：

1. **問 Q1**：它是否是可實際存在的實體？
   - 可以在現實中看到、觸摸？
   - 可以在資料庫中存在一筆記錄？
   - 可以在系統畫面中看到它的獨立呈現？

2. **若為屬性**：
   - 確認它描述的是哪個實體
   - 決定型別（int、string、boolean 等）
   - 決定基數（預設 1，可省略）
   - 如有約束或初始值，一併標註

3. **若為實體，問 Q2**：它是抽象分類，還是已存在的物件？
   - **抽象分類** → 建立新類別
   - **已存在物件** → 歸入（或建立）對應類別，取物件群的屬性交集

### 第四步：展示萃取結果

以列表形式展示萃取結果，請用戶確認：

```
【點的萃取結果】

已辨識詞彙共 N 個：

類別（共 X 個）：
- <ClassName1>
  - 屬性：<attr1>: <type>, <attr2>: <type> [cardinality]
- <ClassName2>
  - 屬性：<attr1>: <type>

屬性歸屬：
- <attr> → 歸屬於 <ClassName>（原因：描述了 <ClassName> 的 <特徵>）

排除詞彙（非點）：
- <word>（原因：動詞/修飾詞/...）

以上萃取是否正確？如需調整請指出。
```

### 第五步：產出 drawio 類別圖

確認後，生成 `.drawio` 格式的 UML 類別圖檔案，輸出至 `${OUTPUT_FILE}`。

---

## drawio 輸出格式

輸出的 `.drawio` 檔案必須是合法的 XML，可直接用 drawio 桌面版開啟。

### UML Class 的 drawio XML 結構

每個類別使用以下結構：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<mxfile host="Claude" modified="2026-01-01T00:00:00.000Z" agent="Claude" version="1.0">
  <diagram name="Class Diagram" id="class-diagram-1">
    <mxGraphModel dx="1200" dy="800" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1169" pageHeight="827" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />

        <!-- 每個類別由三個 mxCell 組成：類別框、類別名稱、屬性區 -->

        <!-- 類別框（容器） -->
        <mxCell id="class-{id}" value="{ClassName}"
          style="swimlane;fontStyle=1;align=center;startSize=26;html=1;whiteSpace=wrap;"
          vertex="1" parent="1">
          <mxGeometry x="{x}" y="{y}" width="{width}" height="{height}" as="geometry" />
        </mxCell>

        <!-- 屬性區 -->
        <mxCell id="attrs-{id}" value="{attr1}: {type1}&#xa;{attr2}: {type2} [{cardinality}]&#xa;..."
          style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;"
          vertex="1" parent="class-{id}">
          <mxGeometry y="26" width="{width}" height="{attr_height}" as="geometry" />
        </mxCell>

      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

### 排版規則

- 類別方塊寬度：至少 160px，根據最長屬性名稱自動調整
- 類別方塊起始高度：26px（類別名稱區）+ 每個屬性 20px
- 類別之間水平間距：40px
- 類別之間垂直間距：40px
- 每行最多放 4 個類別，超過則換行
- 屬性之間使用 `&#xa;` 換行
- 起始座標：x=40, y=40

### 完整範例（象棋）

```xml
<?xml version="1.0" encoding="UTF-8"?>
<mxfile host="Claude" modified="2026-01-01T00:00:00.000Z" agent="Claude" version="1.0">
  <diagram name="Class Diagram" id="class-diagram-1">
    <mxGraphModel dx="1200" dy="800" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1169" pageHeight="827" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
        <mxCell id="class-1" value="棋盤" style="swimlane;fontStyle=1;align=center;startSize=26;html=1;whiteSpace=wrap;" vertex="1" parent="1">
          <mxGeometry x="40" y="40" width="160" height="86" as="geometry" />
        </mxCell>
        <mxCell id="attrs-1" value="縱線: int&#xa;橫線: int" style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;" vertex="1" parent="class-1">
          <mxGeometry y="26" width="160" height="60" as="geometry" />
        </mxCell>
        <mxCell id="class-2" value="棋子" style="swimlane;fontStyle=1;align=center;startSize=26;html=1;whiteSpace=wrap;" vertex="1" parent="1">
          <mxGeometry x="240" y="40" width="160" height="66" as="geometry" />
        </mxCell>
        <mxCell id="attrs-2" value="顏色: int {0=黑色, 1=紅色}" style="text;strokeColor=none;fillColor=none;align=left;verticalAlign=top;spacingLeft=4;spacingRight=4;overflow=hidden;rotatable=0;points=[[0,0.5],[1,0.5]];portConstraint=eastwest;fontStyle=0;html=1;" vertex="1" parent="class-2">
          <mxGeometry y="26" width="160" height="40" as="geometry" />
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>
```

---

## 核心約束

1. **嚴格遵守 SOP**：每個詞彙都必須經過 Q1 → Q2 的判定流程，不可跳步或憑直覺判斷。
2. **先物件後類別**：思路永遠是先辨識物件，再分類成類別。不可直接拍腦袋開類別。
3. **只做點的萃取**：本流程只萃取類別和屬性（點），不處理類別之間的關係（線）。線的萃取是另一個獨立的流程。
4. **嚴格遵守用戶需求**：不添加、不假設、不推測任何需求中未明確說明的內容。所有萃取結果必須有需求文字作為依據。
5. **屬性歸屬必須明確**：每個屬性都必須放在它所描述的目標類別上，不可放錯位置。
6. **drawio 格式正確**：輸出的 .drawio 檔案必須是合法 XML，可直接用 drawio 桌面版開啟。

---

## 完成條件

當以下條件皆滿足時，點的萃取流程完成：

1. 需求故事中所有具備特定意義的詞彙皆已處理（萃取為類別、屬性，或明確排除）。
2. 每個類別至少有一個屬性（若需求中有描述）。
3. 每個屬性都已歸屬到正確的目標類別。
4. 用戶已確認萃取結果。
5. `.drawio` 檔案已輸出至 `${OUTPUT_FILE}`。

```
點的萃取已完成：
- ${OUTPUT_FILE}（X 個類別, Y 個屬性）

可進入下一階段：行為萃取、線的萃取，或其他 OOA 流程。
```
