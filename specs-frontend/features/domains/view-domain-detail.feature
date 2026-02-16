@ignore
Feature: 檢視網域詳情

  用戶檢視特定網域的詳細資訊，依據網域狀態顯示不同操作選項。

  Background:
    Given 用戶 "Alice" 已登入

  # ========== 後置條件 ==========

  Rule: 後置（視覺回饋）- PENDING_DNS 狀態 應顯示 DNS 設定指引與檢查按鈕

    Example: 等待 DNS 設定的網域顯示設定指引
      Given API 回傳以下網域詳情：
        | id         | domain      | status      |
        | dom_abc123 | example.com | PENDING_DNS |
      And API 回傳以下 DNS 設定指引：
        | a_record_host | a_record_value | cname_host | cname_value        |
        | example.com   | 203.0.113.50   | www        | pointing.clouba.net |
      When 用戶前往「網域詳情」頁面
      Then 頁面應顯示 "203.0.113.50"
      And 頁面應顯示 "pointing.clouba.net"
      And 「檢查 DNS」應可見

  Rule: 後置（視覺回饋）- VERIFIED 狀態 應顯示綁定網站選項

    Example: 已驗證的網域顯示綁定網站下拉選單
      Given API 回傳以下網域詳情：
        | id         | domain      | status   |
        | dom_abc123 | example.com | VERIFIED |
      When 用戶前往「網域詳情」頁面
      Then 「綁定網站」應可見
      And 頁面應顯示 "已驗證"

  Rule: 後置（視覺回饋）- LINKED 狀態 應顯示綁定資訊與管理按鈕

    Example: 已綁定的網域顯示綁定的網站與操作按鈕
      Given API 回傳以下網域詳情：
        | id         | domain      | status | website_id | website_name |
        | dom_abc123 | example.com | LINKED | ws_abc123  | 我的部落格   |
      When 用戶前往「網域詳情」頁面
      Then 頁面應顯示 "已綁定"
      And 頁面應顯示 "我的部落格"
      And 「解綁」應可見
      And 「轉移至其他網站」應可見

  Rule: 後置（視覺回饋）- 找不到網域時 應顯示錯誤訊息

    Example: 網域不存在時顯示找不到訊息
      Given API 回傳錯誤 404
      When 用戶前往「網域詳情」頁面
      Then 頁面應顯示 "找不到該網域"
