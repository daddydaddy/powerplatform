<#
.SYNOPSIS
    Work IQ API を PowerShell から呼び出すサンプル
    Sample script to call the Work IQ API from PowerShell.

.DESCRIPTION
    Microsoft 365 Copilot ライセンスがなくても、支出ポリシーで
    「カスタム アプリおよびエージェント向けの Work IQ API」が有効になっていれば、
    Work IQ API を利用できます。
    Even without a Microsoft 365 Copilot license, you can use the Work IQ API
    if "Work IQ API for custom apps and agents" is enabled in a spending policy
    that covers the signed-in user.

    前提条件 / Prerequisites:
    - テナントで Work IQ が有効化されていること（サービス プリンシパルが存在すること）
      Work IQ is enabled in the tenant (its service principal exists).
    - アプリ登録に委任アクセス許可 WorkIQAgent.Ask が付与され、管理者の同意済みであること
      An app registration has the delegated WorkIQAgent.Ask permission
      with admin consent granted.
    - アプリ登録でパブリック クライアント フローが許可されていること
      Public client flows are allowed on the app registration.

    使い方 / Usage:
    下の $tenantId と $clientId を自分のテナント／アプリの値に置き換えて実行します。
    Replace $tenantId and $clientId below with your own tenant/app values, then run.
#>

# ===== 設定 / Settings =====
$tenantId = "<テナントID>"   # Your tenant ID
$clientId = "<クライアントID>" # Your app (client) ID
$scope = "api://workiq.svc.cloud.microsoft/WorkIQAgent.Ask offline_access"

# ===== 1. デバイスコードフローでトークン取得 =====
# ===== 1. Get an access token via the device code flow =====
# ブラウザでサインインできるので、クライアント シークレットは不要です。
# The user signs in through a browser, so no client secret is required.
$dc = Invoke-RestMethod -Method Post `
    -Uri "https://login.microsoftonline.com/$tenantId/oauth2/v2.0/devicecode" `
    -Body @{ client_id = $clientId; scope = $scope }

Write-Host $dc.message # 表示されたURLとコードでブラウザからサインイン / Sign in using the URL and code shown

# サインイン完了までポーリングします。
# Poll until the user completes sign-in.
$token = $null
while (-not $token) {
    Start-Sleep -Seconds $dc.interval
    try {
        $token = Invoke-RestMethod -Method Post `
            -Uri "https://login.microsoftonline.com/$tenantId/oauth2/v2.0/token" `
            -Body @{
                grant_type  = "urn:ietf:params:oauth:grant-type:device_code"
                client_id   = $clientId
                device_code = $dc.device_code
            }
    } catch {
        $err = ($_.ErrorDetails.Message | ConvertFrom-Json).error
        if ($err -ne "authorization_pending") { throw }
    }
}
$accessToken = $token.access_token

# ===== 2. MCPへリクエストを送る関数 =====
# ===== 2. Helper function to send requests to the MCP endpoint =====
# Work IQ API はリモート MCP サーバーとして公開されています。
# The Work IQ API is exposed as a remote MCP server.
$script:sessionId = $null

function Invoke-WorkIq {
    param([hashtable]$Payload)

    $headers = @{
        Authorization = "Bearer $accessToken"
        Accept        = "application/json, text/event-stream"
    }
    # セッションIDが返ってきたら以降のリクエストに付けます。
    # Once the server returns a session ID, include it in subsequent requests.
    if ($script:sessionId) { $headers["Mcp-Session-Id"] = $script:sessionId }

    $res = Invoke-WebRequest -Method Post `
        -Uri "https://workiq.svc.cloud.microsoft/mcp" `
        -Headers $headers -ContentType "application/json" `
        -Body ($Payload | ConvertTo-Json -Depth 10)

    if ($res.Headers["Mcp-Session-Id"]) {
        $script:sessionId = $res.Headers["Mcp-Session-Id"]
    }

    # レスポンスがSSE形式の場合は data: 行を取り出します。
    # If the response is in SSE format, extract the data: line.
    $text = $res.Content
    if ($text -match "(?m)^data:\s*(.+)$") { $text = $Matches[1] }
    if ($text) { return $text | ConvertFrom-Json }
}

# 初期化 / Initialize the MCP session
Invoke-WorkIq @{
    jsonrpc = "2.0"; id = 1; method = "initialize"
    params  = @{
        protocolVersion = "2025-06-18"
        capabilities    = @{}
        clientInfo      = @{ name = "powershell-sample"; version = "1.0" }
    }
} | Out-Null

Invoke-WorkIq @{ jsonrpc = "2.0"; method = "notifications/initialized" } | Out-Null

# ===== 3. askツールで質問する =====
# ===== 3. Ask a question with the "ask" tool =====
function Ask-WorkIq {
    param([string]$Question, [string]$ConversationId)

    $arguments = @{ question = $Question; timeZone = "Asia/Tokyo" }
    # 会話を続けたい場合は前回の conversationId を渡します。
    # Pass the previous conversationId to continue a conversation.
    if ($ConversationId) { $arguments.conversationId = $ConversationId }

    $res = Invoke-WorkIq @{
        jsonrpc = "2.0"; id = 2; method = "tools/call"
        params  = @{ name = "ask"; arguments = $arguments }
    }
    # 回答はTextContentのtextプロパティに入っています
    # （JSON文字列の場合と素のテキストの場合があります）。
    # The answer is in the text property of the TextContent
    # (it may be a JSON string or plain text).
    $text = $res.result.content[0].text
    try { return $text | ConvertFrom-Json } catch { return [pscustomobject]@{ response = $text } }
}

# 質問の例 / Example question
$answer = Ask-WorkIq "今週の予定を教えて"
$answer.response
