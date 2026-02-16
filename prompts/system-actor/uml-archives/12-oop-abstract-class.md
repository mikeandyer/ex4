---
name: oop-abstract-class
description: 將 UML 類別圖中的繼承關係與抽象類別實作為程式碼——抽象方法宣告、子類別覆寫、多型的運用。
args:
  OUTPUT_DIR: src
  CLASS_DIAGRAM_FILE: specs/uml/class-diagram.drawio
input: .drawio 類別圖（來自 OOD 階段產出）+ 程式語言選擇
output: ${OUTPUT_DIR}/ 下對應的類別程式碼檔案
---

# OOP 技法四：抽象類別與多型（Abstract Class & Polymorphism）

---

## 核心概念

### 什麼是抽象類別？

**抽象類別（Abstract Class）** 是一個**不能被直接實例化**的類別。它定義了一組子類別共通的屬性與行為，但其中某些行為（抽象方法）**沒有實作**——由子類別各自提供自己的版本。

| 特性 | 說明 |
|------|------|
| UML 表示 | 類別名稱斜體，或標記 `<<abstract>>` |
| 能否實例化 | **不能**——只能透過子類別實例化 |
| 抽象方法 | 只有簽名，沒有實作體 |
| 具體方法 | 可以有——子類別直接繼承 |
| 屬性 | 可以有——子類別直接繼承 |

### 什麼是多型？

**多型（Polymorphism）** = 同樣的方法呼叫，**不同的子類別有不同的行為**。

```
Player player = new Human();   // 宣告型別：Player，實際型別：Human
player.decide();               // 呼叫的是 Human.decide()

Player player = new AI();      // 宣告型別：Player，實際型別：AI
player.decide();               // 呼叫的是 AI.decide()
```

- **編譯期型別**（Compile-time Type）：變數宣告的型別（Player）
- **執行期型別**（Runtime Type）：實際的物件型別（Human 或 AI）
- **方法分派**（Method Dispatch）：呼叫時執行的是執行期型別的實作

### 什麼時候用抽象類別？

| 條件 | 說明 |
|------|------|
| 多個子類別有共同的父概念 | Player 是 Human 和 AI 的共通概念 |
| 某些行為每個子類別不同 | `decide()` — Human 讀鍵盤，AI 用隨機 |
| 某些行為所有子類別相同 | `getNumber()` — 所有 Player 都有編號 |
| Client 不需要知道具體是哪種子類別 | Game 只知道 Player，不需要知道是 Human 還是 AI |

---

## 抽象類別 vs 介面

| | 抽象類別 | 介面（Interface） |
|---|---|---|
| 可以有屬性 | ✅ | ❌（只有常數） |
| 可以有具體方法 | ✅ | ❌（Java 8+ 可有 default） |
| 可以有抽象方法 | ✅ | ✅（全部都是） |
| 多重繼承 | ❌（只能繼承一個） | ✅（可實作多個） |
| 使用時機 | 子類別有共通狀態與部分共通行為 | 純粹定義行為契約 |

---

## 實作 SOP

### 第一步：辨識繼承階層

從類別圖中找出所有**繼承關係**（空心三角箭頭 △）：

```
          Player（抽象）
           △
          / \
      Human    AI
```

### 第二步：區分共通 vs 各異行為

| 行為 | 共通 or 各異 | 實作位置 |
|------|-------------|---------|
| `getNumber()` | 共通 — 所有玩家都有編號 | 父類別（具體方法） |
| `decide()` | 各異 — 每種玩家不同策略 | 父類別宣告抽象，子類別各自實作 |

### 第三步：實作抽象父類別

```java
public abstract class Player {
    private int number;

    // 建構子（子類別會呼叫）
    public Player(int number) {
        if (number <= 0) {
            throw new IllegalArgumentException("玩家編號必須大於 0");
        }
        this.number = number;
    }

    // 具體方法 — 所有子類別共用
    public int getNumber() {
        return this.number;
    }

    // 抽象方法 — 子類別必須實作
    public abstract Decision decide();
}
```

**關鍵規則：**
- `abstract` 關鍵字標記類別和方法
- 抽象方法沒有方法體（不寫 `{ }`）
- 建構子可以有——但只能被子類別呼叫（`super()`）
- 屬性約束依然透過統一設置點保護

### 第四步：實作具體子類別

每個子類別必須 `@Override` 所有抽象方法：

```java
public class Human extends Player {

    public Human(int number) {
        super(number);  // 呼叫父類別建構子
    }

    @Override
    public Decision decide() {
        // Human 的實作：讀取使用者鍵盤輸入
        Scanner scanner = new Scanner(System.in);
        System.out.println("請選擇（0=剪刀, 1=石頭, 2=布）：");
        int choice = scanner.nextInt();
        return Decision.values()[choice];
    }
}

public class AI extends Player {

    public AI(int number) {
        super(number);  // 呼叫父類別建構子
    }

    @Override
    public Decision decide() {
        // AI 的實作：隨機選擇
        int random = new Random().nextInt(3);
        return Decision.values()[random];
    }
}
```

### 第五步：多型使用

Client（如 Game）只依賴抽象型別，不需知道具體子類別：

```java
public class Game {
    private Player player1;
    private Player player2;

    public Game(Player p1, Player p2) {
        this.player1 = p1;
        this.player2 = p2;
    }

    public void start() {
        // 多型：同樣呼叫 decide()，但行為不同
        Decision d1 = player1.decide();  // 可能是 Human 或 AI
        Decision d2 = player2.decide();  // 可能是 Human 或 AI

        // 比較結果
        if (d1 == d2) {
            System.out.println("平手！");
        } else if (beats(d1, d2)) {
            System.out.println("玩家 " + player1.getNumber() + " 勝利！");
        } else {
            System.out.println("玩家 " + player2.getNumber() + " 勝利！");
        }
    }

    private boolean beats(Decision a, Decision b) {
        return (a == Decision.SCISSORS && b == Decision.PAPER)
            || (a == Decision.ROCK && b == Decision.SCISSORS)
            || (a == Decision.PAPER && b == Decision.ROCK);
    }
}
```

**多型的威力：** 如果未來新增第三種玩家（如 NetworkPlayer），只需新增子類別，Game 完全不需要修改。

---

## 列舉型別（Enum）

當一個屬性只能是固定的幾個值時，使用列舉：

```java
public enum Decision {
    SCISSORS,  // 剪刀
    ROCK,      // 石頭
    PAPER      // 布
}
```

**使用列舉的時機：**
- 值是固定的、有限的
- 不會在執行期動態新增
- 有明確的領域語義

---

## 完整範例：剪刀石頭布

### 類別圖

```
    <<enum>>
    Decision
    ─────────
    SCISSORS
    ROCK
    PAPER

    <<abstract>>              Game
      Player                ─────────
    ─────────              player1: Player
    - number: int          player2: Player
    ─────────              ─────────
    + getNumber(): int     + start(): void
    + decide(): Decision
        △
       / \
   Human   AI
```

### 完整程式碼

```java
// ===== 列舉 =====
public enum Decision {
    SCISSORS, ROCK, PAPER
}

// ===== 抽象類別 =====
public abstract class Player {
    private int number;

    public Player(int number) {
        setNumber(number);
    }

    private void setNumber(int number) {
        if (number <= 0) {
            throw new IllegalArgumentException("編號必須大於 0");
        }
        this.number = number;
    }

    public int getNumber() { return number; }

    public abstract Decision decide();
}

// ===== 子類別：Human =====
public class Human extends Player {
    private Scanner scanner = new Scanner(System.in);

    public Human(int number) {
        super(number);
    }

    @Override
    public Decision decide() {
        System.out.println("玩家 " + getNumber() + " 請選擇（0=剪刀, 1=石頭, 2=布）：");
        int choice = scanner.nextInt();
        if (choice < 0 || choice > 2) {
            throw new IllegalArgumentException("選擇必須是 0, 1, 或 2");
        }
        return Decision.values()[choice];
    }
}

// ===== 子類別：AI =====
public class AI extends Player {
    private Random random = new Random();

    public AI(int number) {
        super(number);
    }

    @Override
    public Decision decide() {
        int choice = random.nextInt(3);
        return Decision.values()[choice];
    }
}

// ===== Game =====
public class Game {
    private Player player1;
    private Player player2;

    public Game(Player p1, Player p2) {
        this.player1 = p1;
        this.player2 = p2;
    }

    public void start() {
        Decision d1 = player1.decide();
        Decision d2 = player2.decide();

        System.out.println("玩家 " + player1.getNumber() + "：" + d1);
        System.out.println("玩家 " + player2.getNumber() + "：" + d2);

        if (d1 == d2) {
            System.out.println("平手！");
        } else if (beats(d1, d2)) {
            System.out.println("玩家 " + player1.getNumber() + " 勝利！");
        } else {
            System.out.println("玩家 " + player2.getNumber() + " 勝利！");
        }
    }

    private boolean beats(Decision a, Decision b) {
        return (a == Decision.SCISSORS && b == Decision.PAPER)
            || (a == Decision.ROCK && b == Decision.SCISSORS)
            || (a == Decision.PAPER && b == Decision.ROCK);
    }
}

// ===== Main =====
public class Main {
    public static void main(String[] args) {
        Player p1 = new Human(1);   // 真人
        Player p2 = new AI(2);      // AI
        Game game = new Game(p1, p2);
        game.start();
    }
}
```

---

## 執行流程

### 第一步：接收輸入

1. 讀取 `.drawio` 類別圖（`${CLASS_DIAGRAM_FILE}`）。
2. 找出所有繼承關係（空心三角箭頭）。
3. 找出所有抽象類別與抽象方法。

### 第二步：逐一實作

對每個繼承階層：
1. 實作抽象父類別（共通屬性 + 具體方法 + 抽象方法）
2. 實作所有具體子類別（`@Override` 抽象方法）
3. 列舉型別（如有）

### 第三步：驗證多型使用

檢查 Client 程式碼是否正確使用多型：
- 變數宣告為父類別型別
- 不依賴具體子類別
- 呼叫抽象方法時不需要 `instanceof` 判斷

### 第四步：展示結果

請用戶確認，然後輸出至 `${OUTPUT_DIR}/`。

---

## 常見陷阱

### 陷阱一：Client 中使用 instanceof 判斷具體型別

| 錯誤 | 正確 |
|------|------|
| `if (player instanceof Human) { ... }` | `player.decide()`（直接呼叫，多型自動分派） |

**規則：如果你在 Client 中用 `instanceof`，幾乎代表你沒有正確使用多型。**

### 陷阱二：忘記呼叫 super() 建構子

| 錯誤 | 正確 |
|------|------|
| 子類別建構子不呼叫 `super()` | `super(number);`（確保父類別屬性正確初始化） |

**規則：子類別建構子第一行必須呼叫父類別建構子。**

### 陷阱三：抽象類別寫了不該有的實作

| 錯誤 | 正確 |
|------|------|
| 在抽象方法中寫 `if (this instanceof Human)` | 宣告為 `abstract`，讓子類別各自實作 |

**規則：抽象方法就是純粹的「契約」，不要在父類別猜測子類別的行為。**

### 陷阱四：直接實例化抽象類別

| 錯誤 | 正確 |
|------|------|
| `Player p = new Player();` | `Player p = new Human(1);` 或 `Player p = new AI(2);` |

**規則：抽象類別不能直接 `new`，必須透過子類別實例化。**

---

## 核心約束

1. **抽象類別不可實例化**：只能透過子類別建立物件。
2. **子類別必須實作所有抽象方法**：否則子類別自己也必須宣告為抽象。
3. **Client 依賴抽象型別**：宣告為父類別型別，透過多型自動分派。
4. **不用 instanceof**：多型取代型別判斷。
5. **統一設置點不變**：父類別的屬性約束依然透過 setter 保護。

---

## 完成條件

1. 所有抽象類別皆已實作（含抽象方法宣告）。
2. 所有具體子類別皆已 `@Override` 所有抽象方法。
3. Client 程式碼使用多型而非 `instanceof`。
4. 列舉型別（如有）已實作。
5. 程式碼可編譯且通過基本測試。
