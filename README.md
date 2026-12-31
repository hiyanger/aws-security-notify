# aws-security-notify

AWSのセキュリティ検知をSecurity Hub CSPMに集め、Slackへ通知する構成を、Terraformで作るリポジトリです。
学習用のため、短期間だけ動かして削除する前提です。1アカウント、東京リージョンだけを対象にしています。

## 全体像

```mermaid
flowchart LR
  config["① AWS Config<br>設定の記録"] --> hub
  gd["① GuardDuty<br>不審な動き"] --> hub
  insp["① Inspector<br>ECRの脆弱性"] --> hub
  hub["① Security Hub CSPM<br>設定チェックと集約"] --> rule["② EventBridge<br>ルール"]
  rule --> sns["② SNS"]
  sns --> q["② Amazon Q Developer<br>（旧AWS Chatbot）"]
  q --> slack["② Slack"]
```

## 通知する条件

| 検知元 | 通知するもの |
|---|---|
| GuardDuty | 重要度Medium以上 |
| Inspector | CRITICALだけ |
| Security Hub CSPMの設定チェック | 違反（FAILED）のうちHIGHとCRITICAL |

どれも、有効（`ACTIVE`）で未対応（`NEW`）の検知だけを通します。条件は`terraform/eventbridge.tf`にあります。

## 作った順番

1回の`apply`で全部作れますが、理解するために次の順で1つずつ作りました。

| 順 | ファイル | 作るもの |
|---|---|---|
| 1 | `config_bucket.tf` | Configの記録を入れるS3バケット |
| 2 | `config.tf` | AWS Config |
| 3 | `security_hub.tf` | Security Hub CSPM |
| 4 | `security_hub_standards.tf` | 設定チェックの基準（FSBP） |
| 5 | `guardduty.tf` | GuardDuty |
| 6 | `sns.tf` | SNSトピック |
| 7 | `slack.tf` | SNSとSlackをつなぐ設定 |
| 8 | `eventbridge.tf` | 通知の条件と送り先 |
| 9 | `inspector.tf` | InspectorとECRのスキャン設定 |
| 10 | `scan_test.tf` | スキャンの確認用リポジトリ。不要なら消してよい |

## 使い方

必要なもの: Terraform 1.17.3、AWS CLI、AWSの認証情報、tfstate用のS3バケット。

`terraform/backend.hcl`を作ります（アカウントIDを含むことがあるため、Gitの管理外です）。

```hcl
bucket = "tfstate用バケットの名前"
region = "ap-northeast-1"
```

先に、SlackとAWSをつなぎます。

1. [Amazon Q Developer in chat applicationsのコンソール](https://console.aws.amazon.com/chatbot/)でSlackを選び、ワークスペースへの接続を許可する
2. 通知先のチャンネルで`/invite @Amazon Q`を送る

`terraform/terraform.tfvars`に、ワークスペースとチャンネルのIDを書きます（Gitの管理外です）。

```hcl
slack_team_id    = "T..."
slack_channel_id = "C..."
```

```bash
cd terraform
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

すでに有効になっているサービスがあると、`apply`が失敗したり、設定が上書きされたりします。先に確認してください。
Config用のサービスリンクロール（`AWSServiceRoleForConfig`）がすでにある場合は、`-var create_config_service_linked_role=false`を付けます。

**注意:** Inspectorを有効にすると、ECRのスキャン設定がリージョン全体で拡張スキャンに変わります。既存のリポジトリにも効きます。

## 費用

東京リージョンの単価です（2026-12-31にAWSの公開価格表と料金ページで確認。税別）。

| サービス | 無料トライアル | トライアル後の単価（USD） |
|---|---|---|
| AWS Config | 料金ページに記載なし | 記録1件 0.003 |
| Security Hub CSPM | 30日 | チェック1回 0.001（10万回まで） |
| GuardDuty | 30日 | CloudTrail管理イベント100万件 4.72、VPCフローログとDNSログ1GB 1.18（500GBまで）。ほかに保護プランごとの料金 |
| Inspector（ECR） | 15日 | push時のスキャン1回 0.11 |

トライアルは、そのサービスを初めて使うアカウントが対象です。Config以外は、過去に使っていると最初から費用がかかることがあります。
Security Hub CSPMが作るConfigルールに、ルールの評価料金はかかりません。

## 削除

```bash
cd terraform
terraform destroy
```

`destroy`の後も残るもの:

- サービスリンクロールの一部（GuardDuty、Inspector、Security Hubが自動で作ったもの）。費用はかからない
- Security Hub CSPMの検知。有効なものは90日、アーカイブ済みは30日で消える
- ECRのスキャン設定。基本スキャンに戻るが、元の設定が違っていた場合は手で戻す

## 学習用に簡略化している点

- 同じ検知の通知が、更新のたびにまた届くことがある。確認した検知は、Security Hub CSPMの画面で`NOTIFIED`か`SUPPRESSED`に変える
- 東京リージョンだけを見る。ほかのリージョンの不審な動きは検知できない
- Configの記録を入れるバケットは、中身ごと`destroy`で消える
