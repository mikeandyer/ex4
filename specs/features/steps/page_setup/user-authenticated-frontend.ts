/**
 * Page-Setup Handler: 前端用戶認證狀態
 *
 * 對應 Gherkin:
 *   Given 用戶 "Alice" 已登入，角色為 "EDITOR"
 *   Given 用戶未登入
 *
 * 前端認證策略：透過 evaluate_script 將 mock JWT 存入 localStorage，
 * 讓前端應用在載入時讀取 token。
 */
import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 已登入，角色為 {string}', async function (this: CustomWorld, userName: string, role: string) {
  const token = this.jwtHelper.generateToken(userName, role);
  this.memo.set(`${userName}_token`, token);
  this.memo.set('currentUser', userName);
  this.memo.set('authToken', token);
});

Given('用戶未登入', async function (this: CustomWorld) {
  // 不設定 token — 前端應偵測到未認證狀態
  this.memo.delete('authToken');
  this.memo.delete('currentUser');
});
