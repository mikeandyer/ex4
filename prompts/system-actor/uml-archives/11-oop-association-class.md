---
name: oop-association-class
description: 將 UML 類別圖中的關聯類別實作為程式碼——建立中間人橋樑類別，管理關聯的生命週期（建立、查詢、斷開），承載關聯本身的屬性與行為。
args:
  OUTPUT_DIR: src
  CLASS_DIAGRAM_FILE: specs/uml/class-diagram.drawio
input: .drawio 類別圖（來自 OOD 階段產出）+ 程式語言選擇
output: ${OUTPUT_DIR}/ 下對應的類別程式碼檔案
---

# OOP 技法三：關聯類別（Association Class）

---

## 核心概念

### 什麼是關聯類別的程式實作？

在 OOA 階段（05-ooa-association-class），我們已經辨識出「線上的點」——當一條關聯線本身擁有屬性或行為時，就需要一個類別來承載它。

在 OOP 階段，這個關聯類別成為一個**中間人（Intermediary）**或**橋樑（Bridge）**：

```
原本：  A ─────── B
現在：  A ──→ AssociationClass ←── B
```

- A 和 B 不再直接持有對方的引用
- 兩者都透過 AssociationClass 間接連結
- AssociationClass 持有 A 和 B 的引用，並承載關聯本身的屬性與行為

---

## 關聯類別的結構

```java
class AssociationClass {
    // 必要：關聯兩端的引用
    private final SideA sideA;   // 必須有
    private final SideB sideB;   // 必須有

    // 關聯本身的屬性
    @Nullable
    private Integer grade;       // 可能在建立時尚未設定

    // 建構子：建立關聯時，兩端都必須已知
    public AssociationClass(SideA a, SideB b) {
        this.sideA = a;
        this.sideB = b;
        this.grade = null;  // 尚未評分
    }

    // 關聯本身的行為
    public void receiveGrade(int grade) {
        // 驗證
        this.grade = grade;
    }
}
```

---

## 實作 SOP

### 第一步：建立關聯類別

1. 建立新的類別，命名為這段關係的名詞化（如「修課」→ `LectureAttendance`）。
2. 建構子接收關聯兩端的物件（皆為必要參數）。
3. 宣告關聯本身的屬性。

### 第二步：調整兩端類別的引用

關聯兩端的類別不再直接引用對方，改為引用**關聯類別**：

```
// 調整前
class Student {
    private Lecture lecture;  // 直接引用
}

// 調整後
class Student {
    @Nullable
    private LectureAttendance attendance;  // 引用關聯類別
}
```

### 第三步：實作生命週期操作

關聯類別有三個核心生命週期操作：

| 操作 | 說明 | 由誰觸發 |
|------|------|---------|
| 建立（Sign Up） | 建立關聯 = 建立 AssociationClass 實例 | 通常由關聯的一端（擁有方）觸發 |
| 使用（Use） | 操作關聯本身的屬性或行為 | 任何持有引用的一方 |
| 斷開（Sign Off） | 斷開關聯 = 將引用設為 null | 擁有方觸發 |

### 第四步：確保雙向一致性

建立關聯時，兩端都必須知道這個關聯類別：

```java
// Lecture 作為擁有方，負責建立關聯
class Lecture {
    @Nullable
    private LectureAttendance attendance;

    public LectureAttendance signUp(Student student) {
        // 1. 前提驗證
        if (this.attendance != null) {
            throw new IllegalStateException("已有學生報名");
        }

        // 2. 建立關聯類別實例
        LectureAttendance att = new LectureAttendance(student, this);

        // 3. 雙方都記住這個關聯
        this.attendance = att;
        student.setAttendance(att);

        return att;
    }

    public void signOff() {
        if (this.attendance != null) {
            // 通知另一端斷開
            this.attendance.getStudent().setAttendance(null);
            this.attendance = null;
        }
    }
}
```

---

## 完整範例：學生、課程、修課

### 類別圖

```
Student ←→ LectureAttendance ←→ Lecture
(0..1)      (student, lecture,       (0..1)
             grade)
```

### 領域知識

- 每門特別課程同時只能有 1 位學生修課
- 每位學生同時只能修 1 門特別課程
- 修課有「成績」屬性（報名時尚未評分）
- 課程負責「報名」和「退選」操作
- 修課（關聯類別）負責「接收成績」操作

### 程式碼

```java
// ===== 關聯類別 =====
public class LectureAttendance {
    private final Student student;   // 必要：哪個學生
    private final Lecture lecture;    // 必要：哪門課
    @Nullable
    private Integer grade;           // 可選：成績（尚未評分時為 null）

    public LectureAttendance(Student student, Lecture lecture) {
        if (student == null || lecture == null) {
            throw new IllegalArgumentException("學生和課程都不可為空");
        }
        this.student = student;
        this.lecture = lecture;
        this.grade = null;
    }

    public void receiveGrade(int grade) {
        if (grade < 0 || grade > 100) {
            throw new IllegalArgumentException("成績必須在 0~100 之間");
        }
        this.grade = grade;
    }

    // Getters
    public Student getStudent() { return student; }
    public Lecture getLecture() { return lecture; }
    @Nullable
    public Integer getGrade() { return grade; }
}

// ===== 學生（被動方） =====
public class Student {
    private String name;
    @Nullable
    private LectureAttendance attendance;

    public Student(String name) {
        this.name = name;
        this.attendance = null;
    }

    // 被動方的 setter
    void setAttendance(@Nullable LectureAttendance attendance) {
        this.attendance = attendance;
    }

    public String getName() { return name; }
    @Nullable
    public LectureAttendance getAttendance() { return attendance; }
}

// ===== 課程（擁有方） =====
public class Lecture {
    private String name;
    @Nullable
    private LectureAttendance attendance;

    public Lecture(String name) {
        this.name = name;
        this.attendance = null;
    }

    // 報名：建立關聯
    public LectureAttendance signUp(Student student) {
        if (this.attendance != null) {
            throw new IllegalStateException("此課程已有學生報名");
        }
        if (student.getAttendance() != null) {
            throw new IllegalStateException("該學生已報名其他課程");
        }

        LectureAttendance att = new LectureAttendance(student, this);
        this.attendance = att;
        student.setAttendance(att);
        return att;
    }

    // 退選：斷開關聯
    public void signOff() {
        if (this.attendance == null) {
            throw new IllegalStateException("沒有學生報名，無法退選");
        }
        this.attendance.getStudent().setAttendance(null);
        this.attendance = null;
    }

    // 評分：操作關聯的屬性
    public void gradeStudent(int grade) {
        if (this.attendance == null) {
            throw new IllegalStateException("沒有學生報名，無法評分");
        }
        this.attendance.receiveGrade(grade);
    }

    public String getName() { return name; }
    @Nullable
    public LectureAttendance getAttendance() { return attendance; }
}
```

### 使用範例

```java
Student alice = new Student("Alice");
Lecture oop = new Lecture("物件導向程式設計");

// 報名
LectureAttendance att = oop.signUp(alice);
// 此時：oop.attendance == att, alice.attendance == att

// 評分
oop.gradeStudent(95);
// 此時：att.getGrade() == 95

// 退選
oop.signOff();
// 此時：oop.attendance == null, alice.attendance == null
```

---

## 執行流程

### 第一步：接收輸入

1. 讀取 `.drawio` 類別圖（`${CLASS_DIAGRAM_FILE}`）。
2. 找出所有關聯類別（虛線連接到關聯線的類別）。

### 第二步：逐一實作

對每個關聯類別：
1. 建立中間人類別（含兩端引用 + 關聯屬性）
2. 調整兩端類別的引用（改為引用關聯類別）
3. 辨識擁有方與被動方
4. 實作生命週期操作（建立、使用、斷開）

### 第三步：展示結果

請用戶確認，然後輸出至 `${OUTPUT_DIR}/`。

---

## 常見陷阱

### 陷阱一：兩端直接引用對方，沒有經過關聯類別

| 錯誤 | 正確 |
|------|------|
| Student 直接持有 Lecture 引用 | Student 持有 LectureAttendance 引用 |

**規則：有了關聯類別，兩端必須透過它來連結，不再直接引用對方。**

### 陷阱二：建立關聯時忘記更新兩端

| 錯誤 | 正確 |
|------|------|
| 只設定 `lecture.attendance = att;` | 同時設定 `lecture.attendance` 和 `student.attendance` |

**規則：關聯類別建立時，兩端都必須收到引用。**

### 陷阱三：沒有前提驗證

| 錯誤 | 正確 |
|------|------|
| 不檢查學生是否已報名就建立新關聯 | 先檢查 `student.attendance == null` |

**規則：建立關聯前，驗證兩端是否都「有空位」。**

---

## 核心約束

1. **中間人模式**：關聯類別的建構子必須接收兩端物件。
2. **兩端一致性**：建立/斷開關聯時，兩端的引用都必須更新。
3. **前提驗證**：建立前檢查是否違反基數約束。
4. **擁有方負責**：擁有方觸發建立/斷開，被動方只接收。
5. **關聯屬性的生命週期**：關聯屬性（如成績）只在關聯存在時有意義。

---

## 完成條件

1. 所有關聯類別皆已實作為中間人類別。
2. 兩端類別的引用已調整為引用關聯類別。
3. 生命週期操作（建立/使用/斷開）皆已實作。
4. 前提驗證完整。
5. 程式碼可編譯且通過基本測試。
