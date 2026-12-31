# Copilot Credit Report

## 概要

Copilotクレジットの消費量をPower Automateで毎日記録し、Power BIで見える化するフローです。

ソリューションZIP: [CopilotCreditReport_1_0_0_1.zip](./solution/CopilotCreditReport_1_0_0_1.zip)

### フロー全体像

![フロー全体像](images/flow-overview.png)

## 使い方

1. ソリューションをPower Platform環境にインポートします。
2. フロー「CopilotCreditReport-Daily」を開き、`Initialize`スコープ内の`tenantId`、`clientId`、`clientSecret`を自分の値に書き換えます。
   - `tenantId`: `YourTenantId`
   - `clientId`: `YourAppID`
   - `clientSecret`: `YourAppSecret`
3. `clientSecret`のアクションでは、セキュリティで保護された入力と出力をオンにしてください。

### 値の設定場所

![プレースホルダーの設定場所](images/placeholders.png)

詳しい手順は[Qiitaの記事](https://qiita.com/DaddyDaddy/items/427812264b8d718a9c93)を参照してください。

## Overview

This Power Automate flow records Copilot credit consumption daily and visualizes it in Power BI.

Solution ZIP: [CopilotCreditReport_1_0_0_1.zip](./solution/CopilotCreditReport_1_0_0_1.zip)

### Flow overview

![Flow overview](images/flow-overview.png)

## Setup

1. Import the solution into your Power Platform environment.
2. Open the **CopilotCreditReport-Daily** flow and replace `tenantId`, `clientId`, and `clientSecret` in the `Initialize` scope with your own values.
   - `tenantId`: `YourTenantId`
   - `clientId`: `YourAppID`
   - `clientSecret`: `YourAppSecret`
3. For the `clientSecret` action, turn on **Secure Inputs** and **Secure Outputs**.

### Where to set the values

![Placeholder settings](images/placeholders.png)

See the [Qiita article](https://qiita.com/DaddyDaddy/items/427812264b8d718a9c93) for detailed instructions.
