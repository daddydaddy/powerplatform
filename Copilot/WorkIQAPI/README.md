# Copilot

Microsoft 365 Copilot / Work IQ API 関連のサンプルです。
Samples related to Microsoft 365 Copilot and the Work IQ API.

## Ask-WorkIq.ps1

Work IQ API を PowerShell から呼び出すサンプルスクリプトです。
A sample PowerShell script that calls the Work IQ API.

Microsoft 365 Copilot ライセンスがなくても、支出ポリシーで
「カスタム アプリおよびエージェント向けの Work IQ API」が有効になっていれば利用できます。
Even without a Microsoft 365 Copilot license, you can use it if
"Work IQ API for custom apps and agents" is enabled in a spending policy
that covers the signed-in user.

### 前提条件 / Prerequisites

- テナントで Work IQ が有効化されていること（サービス プリンシパルが存在すること）
  Work IQ is enabled in the tenant (its service principal exists).
- アプリ登録に委任アクセス許可 `WorkIQAgent.Ask` が付与され、管理者の同意済みであること
  An app registration has the delegated `WorkIQAgent.Ask` permission
  with admin consent granted.
- アプリ登録でパブリック クライアント フローが許可されていること
  Public client flows are allowed on the app registration.
- 支出ポリシーに対象ユーザーが含まれ、「カスタム アプリおよびエージェント向けの Work IQ API」が有効であること
  A spending policy covers the user and includes
  "Work IQ API for custom apps and agents".

### 使い方 / Usage

1. スクリプト冒頭の `$tenantId` と `$clientId` を自分のテナント／アプリの値に置き換えます。
   Replace `$tenantId` and `$clientId` at the top of the script
   with your own tenant/app values.
2. PowerShell でスクリプトを実行します。
   Run the script in PowerShell.
3. 表示された URL とコードでブラウザからサインインします。
   Sign in through a browser using the URL and code shown.
4. `ask` ツールへの質問結果が表示されます。
   The answer from the `ask` tool is displayed.

```powershell
.\Ask-WorkIq.ps1
```

### 仕組み / How it works

- デバイスコードフローでアクセストークンを取得します（クライアント シークレット不要）。
  Gets an access token via the device code flow (no client secret required).
- Work IQ API のリモート MCP エンドポイント `https://workiq.svc.cloud.microsoft/mcp` に
  JSON-RPC で `initialize` → `notifications/initialized` → `tools/call`（`ask`）を送ります。
  Sends JSON-RPC `initialize` → `notifications/initialized` → `tools/call` (`ask`)
  to the Work IQ remote MCP endpoint `https://workiq.svc.cloud.microsoft/mcp`.
- 回答は TextContent の `text` プロパティに入っています
  （JSON 文字列の場合と素のテキストの場合があります）。
  The answer is in the `text` property of the TextContent
  (it may be a JSON string or plain text).

### 注意 / Notes

- 実行のたびに Copilot クレジットを消費します。支出ポリシーの上限は低めに設定することをおすすめします。
  Each run consumes Copilot credits. Setting a low spending-policy limit is recommended.
- 消費量がコスト管理画面に反映されるまで時間がかかる場合があります。
  Consumption may take some time to appear in the cost management screens.

### 詳しい解説 / Detailed explanation

セットアップ手順やつまずきポイントは、Qiitaの記事で詳しく説明しています。
The setup steps and pitfalls are explained in detail in this Qiita article:

https://qiita.com/DaddyDaddy/items/eb3987107d64c0833749
