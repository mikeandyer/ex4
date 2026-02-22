Feature: ValidateCreateInput

  Background:
    Given 系統中有以下用戶：
      | name  | role   |
      | Alice | AUTHOR |

  # ========== 前置條件 ==========

  Rule: 前置（參數）- 檔案為必填

    Example: 未提供檔案時操作失敗
      When 系統驗證上傳媒體輸入，file 未提供，mimeType "image/jpeg"，fileSize 1024
      Then 操作失敗
      And 錯誤訊息應為 "file is required"

  Rule: 前置（參數）- mimeType 必須在允許清單中

    Example: 不允許的 MIME 類型操作失敗（exe）
      When 系統驗證上傳媒體輸入，file "malware.exe"，mimeType "application/x-msdownload"，fileSize 1024
      Then 操作失敗
      And 錯誤訊息應為 "file type not allowed"

    Example: 不允許的 MIME 類型操作失敗（php）
      When 系統驗證上傳媒體輸入，file "shell.php"，mimeType "application/x-httpd-php"，fileSize 512
      Then 操作失敗
      And 錯誤訊息應為 "file type not allowed"

  Rule: 前置（參數）- 檔案大小不得超過系統上傳限制

    Example: 檔案大小超過限制時操作失敗
      When 系統驗證上傳媒體輸入，file "large-video.mp4"，mimeType "video/mp4"，fileSize 536870912
      Then 操作失敗
      And 錯誤訊息應為 "file size exceeds the limit"

  # ========== 後置條件 ==========

  Rule: 後置（狀態）- 合法的檔案類型與大小時驗證成功

    Example: JPEG 圖片驗證成功
      When 系統驗證上傳媒體輸入，file "photo.jpg"，mimeType "image/jpeg"，fileSize 2048000
      Then 操作成功

    Example: PNG 圖片驗證成功
      When 系統驗證上傳媒體輸入，file "screenshot.png"，mimeType "image/png"，fileSize 1024000
      Then 操作成功

    Example: PDF 文件驗證成功
      When 系統驗證上傳媒體輸入，file "document.pdf"，mimeType "application/pdf"，fileSize 512000
      Then 操作成功

    Example: MP4 影片驗證成功
      When 系統驗證上傳媒體輸入，file "video.mp4"，mimeType "video/mp4"，fileSize 10240000
      Then 操作成功
