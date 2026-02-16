---
name: ooa-line-extraction
description: 從需求故事中萃取類別之間的關係（線），辨識依賴與關聯，更新既有的 .drawio 類別圖。
args:
  OUTPUT_DIR: specs/uml
  OUTPUT_FILE: ${OUTPUT_DIR}/class-diagram.drawio
input: 需求故事（.md 檔案）+ 既有的 .drawio 類別圖（來自萃取行為及操作02-ooa-behavior-operation-extraction）
output: ${OUTPUT_FILE}（更新後）
---

# 線的萃取（OOA — 物件導向分析）

---

## 前置條件

本流程的輸入是「萃取行為及操作」的產出——一份已包含類別、屬性、操作的 `.drawio` 類別圖。在此基礎上，我們要為類別之間加上關係（線）。

---

## 核心概念

類別圖由「點」（類別、屬性、操作）和「線」（關係）構成。前面我們已經萃取完所有的點，現在開始萃取線。

### 關係的五種類型（由弱到強）

| 強度 | 類型 | 中文 | 動態/靜態 | 語義 |
|------|------|------|-----------|------|
| 最弱 | Dependency | 依賴 | 動態 | 「用到」 |
| 弱 | Association | 關聯 | 靜態 | 「擁有...的關係」 |
| 中 | Aggregation | 聚合 | 靜態 | 「主宰控制」 |
| 強 | Composition | 複合 | 靜態 | 「整體-部分」 |
| 最強 | Generalization | 一般化/繼承 | 靜態 | 「是一種」 |

**本流程只處理前兩種：依賴（Dependency）和關聯（Association）。** 聚合、複合、關聯類別由後續流程處理。

### 兩個維度

- **動態 vs 靜態**：關係只在行為執行時才存在（動態），還是即使沒有行為也一直存在（靜態）？
- **強度**：關係的緊密程度。

---

## 依賴（Dependency）

### 定義
只在行為執行期間才存在的關係。行為結束，關係就消失。強度最低。

### 語義
**「用到」**（uses）— A 在某個行為中用到了 B，但行為結束後 A 和 B 就沒有關係了。

### UML 符號
**虛線箭頭** `- - - →`（從使用者指向被使用者）

### 辨識方式
- 這段關係是否只在某個行為中才存在？
- 行為結束後，兩者之間是否還有關係？
  - **行為結束就沒關係了** → 依賴

### 範例
| 需求描述 | 關係 | 說明 |
|---------|------|------|
| 「人使用啞鈴來健身」 | 人 --→ 啞鈴 | 只在健身時才用到啞鈴，健身完就沒關係了 |
| 「結帳時建立一筆新訂單」 | 購物車 --→ 訂單 | 結帳行為中用到訂單，行為結束後購物車不再持有訂單 |

### 特殊情況：建立新物件 = 依賴
在行為中建立（new）一個新物件，也算是依賴。因為建立行為結束後，建立者不一定持續持有該物件。

---

## 關聯（Association）

### 定義
持續存在的「擁有...的關係」。即使沒有任何行為在執行，關係也一直存在。

### 語義
**「擁有...的關係」**（has a）— A 和 B 之間有一段長期存在的客觀事實關係。

### UML 符號
- **單向關聯**：**實線箭頭** `——→`（只有一方能看到另一方）
- **雙向關聯**：**實線無箭頭** `————`（雙方都能看到對方）

### 辨識方式
核心問題：**能否用「有...的關係」或「沒有...的關係」來改寫？**

- 「老師教這門課一整個學期」→ 老師**有**課程的關係 → 關聯
- 「人追求另一個人」→ 人**有**追求對象的關係 → 關聯

### 方向性判斷
- **單向**：只有 A 需要知道 B 的存在（A → B）
- **雙向**：A 和 B 都需要知道對方的存在（A — B）

### 多重性（Multiplicity）
關聯線的兩端標註多重性，表示數量關係：

| 符號 | 意義 |
|------|------|
| `1` | 恰好 1 個 |
| `0..1` | 0 或 1 個 |
| `*` | 0 到多個 |
| `1..*` | 1 到多個 |
| `0..3` | 0 到 3 個 |

### 範例
| 需求描述 | 關係 | 多重性 | 說明 |
|---------|------|--------|------|
| 「老師教這門課一整個學期」 | 老師 ——→ 課程 | 1 對 * | 老師可教多門課，持續整個學期 |
| 「棋盤上有 32 個棋子」 | 棋盤 ——→ 棋子 | 1 對 0..32 | 棋盤持續擁有棋子 |
| 「人追求另一個人」 | 人 ——→ 人 | * 對 * | 自迴圈關聯（recursive） |

### 特殊類型：自迴圈關聯（Recursive Association）
同一個類別和自己之間的關係。例如：
- 人追求人（追求者 → 被追求者）
- 員工管理員工（主管 → 部屬）

---

## 線的萃取 SOP

```
閱讀需求故事，辨識類別之間的關係
  │
  ├─ Q1: 兩個類別之間是否有關係？
  │   │
  │   ├─ 否 → 跳過
  │   │
  │   └─ 是 → Q2: 這段關係只在行為中才存在嗎？
  │       │
  │       ├─ 是 → 「依賴」（Dependency）
  │       │         → 虛線箭頭：使用者 --→ 被使用者
  │       │
  │       └─ 否 → 「關聯」（Association）
  │                 → Q3: 方向性？
  │                 │   ├─ 單向 → 實線箭頭 ——→
  │                 │   └─ 雙向 → 實線無箭頭 ————
  │                 │
  │                 → Q4: 多重性？
  │                     → 標註兩端的數量（1, *, 0..1, 等）
```

---

## 常見陷阱

### 陷阱一：把關聯誤判為依賴

| 需求 | 錯誤 | 正確 |
|------|------|------|
| 「老師教這門課一整個學期」 | 依賴（教學只是行為） | **關聯**（整個學期都持續存在） |

**規則：問「行為結束後，關係還在嗎？」整個學期都在 → 關聯。**

### 陷阱二：忽略自迴圈關聯

| 需求 | 遺漏 | 正確 |
|------|------|------|
| 「人可以追求另一個人」 | 只看到「人」一個類別，沒畫線 | **人 ——→ 人**（自迴圈關聯） |

**規則：同一類別的不同物件之間也可以有關係。**

### 陷阱三：多重性標錯方向

| 需求 | 錯誤 | 正確 |
|------|------|------|
| 「一個老師可以教多門課」 | 老師端標 *，課程端標 1 | 老師端標 **1**，課程端標 **\*** |

**規則：多重性標在對方那一端。「一個老師對應多門課」→ 課程端標 \*，老師端標 1。**

---

## 執行流程

### 第一步：讀取既有類別圖

讀取 `${OUTPUT_FILE}`，了解目前已有的類別、屬性、操作。

### 第二步：辨識關係

逐句閱讀需求故事，找出所有類別之間的關係，依照 SOP 分類為依賴或關聯。

### 第三步：展示萃取結果

```
【線的萃取結果】

依賴（共 X 條）：
- <ClassA> --→ <ClassB>（來源行為：<behavior description>）

關聯（共 Y 條）：
- <ClassA> ——→ <ClassB>（多重性：<A端> 對 <B端>）
  說明：<relationship description>

以上萃取是否正確？如需調整請指出。
```

### 第四步：更新 drawio 類別圖

確認後，更新 `${OUTPUT_FILE}`，加上所有的依賴線和關聯線。

---

## drawio 輸出格式

### 依賴線（虛線箭頭）

```xml
<mxCell id="dep-{id}" value=""
  style="endArrow=open;endSize=12;dashed=1;html=1;edgeStyle=orthogonalEdgeStyle;rounded=1;"
  edge="1" source="class-{sourceId}" target="class-{targetId}" parent="1">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
```

### 關聯線 — 單向（實線箭頭）

```xml
<mxCell id="assoc-{id}" value=""
  style="endArrow=open;endSize=12;html=1;edgeStyle=orthogonalEdgeStyle;rounded=1;"
  edge="1" source="class-{sourceId}" target="class-{targetId}" parent="1">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
```

### 關聯線 — 雙向（實線無箭頭）

```xml
<mxCell id="assoc-{id}" value=""
  style="endArrow=none;html=1;edgeStyle=orthogonalEdgeStyle;rounded=1;"
  edge="1" source="class-{sourceId}" target="class-{targetId}" parent="1">
  <mxGeometry relative="1" as="geometry" />
</mxCell>
```

### 多重性標籤

在關聯線的兩端加上多重性標籤：

```xml
<!-- 來源端多重性 -->
<mxCell id="mult-src-{id}" value="{multiplicity}"
  style="edgeLabel;html=1;align=left;verticalAlign=bottom;resizable=0;points=[];"
  vertex="1" connectable="0" parent="assoc-{id}">
  <mxGeometry x="-0.8" relative="1" as="geometry">
    <mxPoint x="-5" y="-5" as="offset" />
  </mxGeometry>
</mxCell>

<!-- 目標端多重性 -->
<mxCell id="mult-tgt-{id}" value="{multiplicity}"
  style="edgeLabel;html=1;align=right;verticalAlign=bottom;resizable=0;points=[];"
  vertex="1" connectable="0" parent="assoc-{id}">
  <mxGeometry x="0.8" relative="1" as="geometry">
    <mxPoint x="5" y="-5" as="offset" />
  </mxGeometry>
</mxCell>
```

---

## 核心約束

1. **本流程只處理依賴和關聯**：聚合、複合、關聯類別由後續流程處理。先以關聯表示，後續再升級。
2. **依賴 vs 關聯的判斷必須基於需求**：不可憑直覺，必須問「行為結束後關係還在嗎？」
3. **多重性必須明確**：每條關聯線的兩端都要標註多重性。
4. **嚴格遵守用戶需求**：不添加需求中未提及的關係。
5. **drawio 格式正確**：輸出的 .drawio 檔案必須是合法 XML。

---

## 完成條件

1. 需求故事中所有類別間的關係皆已辨識。
2. 每條關係都正確分類為依賴或關聯。
3. 每條關聯都標註了方向性和多重性。
4. 用戶已確認萃取結果。
5. `.drawio` 檔案已更新至 `${OUTPUT_FILE}`。

```
線的萃取已完成：
- ${OUTPUT_FILE}（X 條依賴, Y 條關聯）

可進入下一階段：聚合與複合（升級關聯），或其他 OOA 流程。
```
