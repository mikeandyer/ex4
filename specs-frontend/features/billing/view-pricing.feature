@ignore
Feature: 瀏覽定價方案
  用戶導航至定價頁面，查看平台提供的付費方案與價格。
  此為公開頁面，不需登入即可瀏覽。

  Background:
    Given 用戶在「方案定價」頁面

  Rule: 後置（視覺回饋） - 頁面 應 顯示所有定價方案卡片

    Example: 顯示多個定價方案
      Given API 回傳以下定價方案：
        | price_id                   | product_name   | amount | currency | interval |
        | price_starter_monthly      | Starter        | 900    | usd      | month    |
        | price_pro_monthly          | Pro            | 2500   | usd      | month    |
      Then 頁面應顯示以下定價方案：
        | product_name | amount | currency | interval |
        | Starter      | 900    | usd      | month    |
        | Pro          | 2500   | usd      | month    |

    Example: 顯示單一定價方案
      Given API 回傳以下定價方案：
        | price_id                   | product_name   | amount | currency | interval |
        | price_starter_monthly      | Starter        | 900    | usd      | month    |
      Then 頁面應顯示以下定價方案：
        | product_name | amount | currency | interval |
        | Starter      | 900    | usd      | month    |

  Rule: 後置（視覺回饋） - 頁面 應 在取得方案中顯示載入狀態

    Example: 取得方案資料時顯示載入狀態
      Then 應顯示載入狀態
