Feature: 管理待審留言

  Background:
    Given 用戶 "Alice" 已登入
    And 用戶在「Dashboard」頁面
    And API 回傳以下留言：
      | id        | author_name | status |
      | comment-1 | Bob         | hold   |

  # ========== 前置條件 ==========

  Rule: 前置（頁面狀態）- 留言小工具必須顯示待審留言

    Example: 有待審留言時留言小工具顯示留言資訊
      Then 頁面應顯示 "Bob"

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- 核准留言後該留言應從待審清單移除

    Example: 點擊「核准」後 Bob 的留言從清單消失
      When 用戶點擊「核准」
      Then 「Bob 的留言」應不可見

  Rule: 後置（視覺回饋）- 將留言移至垃圾桶後該留言應從待審清單移除

    Example: 點擊「移至垃圾桶」後 Bob 的留言從清單消失
      When 用戶點擊「移至垃圾桶」
      Then 「Bob 的留言」應不可見

  Rule: 後置（視覺回饋）- 標記留言為垃圾後該留言應從待審清單移除

    Example: 點擊「標記為垃圾」後 Bob 的留言從清單消失
      When 用戶點擊「標記為垃圾」
      Then 「Bob 的留言」應不可見
