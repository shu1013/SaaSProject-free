# Terraform Web Pack Free

TerraformでAWS上にEC2 1台のWebサーバーを作成し、ブラウザで公開ページを確認するための無料版です。

学習・検証・AWS公開体験を目的とした最小構成です。本番運用向けのHTTPS、独自ドメイン、DB、監視、バックアップは含みません。

## 作成されるAWSリソース

- VPC
- Public Subnet
- Internet Gateway
- Route Table
- Security Group
- EC2 Instance
- IAM Role for SSM
- IAM Instance Profile

## 含まれないもの

- SSH鍵管理
- SSH接続
- Elastic IP
- HTTPS
- 独自ドメイン
- ALB
- RDS
- CloudWatch Alarm
- バックアップ

EC2への接続はSSHではなく、SSM Session Managerを前提にしています。

## 事前準備

### 1. Terraform用IAMユーザーを作成する

AWSマネジメントコンソールで、Terraform実行用のIAMユーザーを作成します。

1. AWSマネジメントコンソールにサインインします。
2. 検索欄で `IAM` を開きます。
3. 左メニューの `Users` または `ユーザー` を開きます。
4. `Create user` または `ユーザーを作成` を選びます。
5. ユーザー名を入力します。

例:

```text
terraform-web-pack-user
```

6. AWSマネジメントコンソールへのログイン権限は不要なので、コンソールアクセスは付けなくてOKです。
7. 権限設定で `Attach policies directly` または `ポリシーを直接アタッチする` を選びます。
8. 学習・検証用のAWSアカウントで試す場合は、まず動作確認を優先して `AdministratorAccess` を付与すると進めやすいです。
9. 内容を確認してIAMユーザーを作成します。

実運用や共有AWSアカウントで使う場合は、`AdministratorAccess` ではなく必要な権限だけに絞ってください。

### 2. アクセスキーを作成する

作成したIAMユーザーで、AWS CLIから使うためのアクセスキーを発行します。

1. IAMの `Users` または `ユーザー` から、作成したIAMユーザーを開きます。
2. `Security credentials` または `セキュリティ認証情報` タブを開きます。
3. `Create access key` または `アクセスキーを作成` を選びます。
4. ユースケースを選ぶ画面が出た場合は `Command Line Interface (CLI)` を選びます。
5. 説明タグは任意です。例として `terraform-free` などを付けます。
6. アクセスキーを作成します。

作成後、以下の2つを控えます。

- Access key ID
- Secret access key

`Secret access key` は作成直後しか確認できません。必ず安全な場所に保存してください。

アクセスキーは外部に共有しないでください。GitHubやREADME、チャット、スクリーンショットに貼らないように注意してください。

### 3. AWS CLIをインストールする

AWS CLIをインストールします。

Windowsの場合:

```powershell
msiexec.exe /i https://awscli.amazonaws.com/AWSCLIV2.msi
```

インストール後、PowerShellを開き直して確認します。

```powershell
aws --version
```

macOSの場合:

```bash
curl "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "AWSCLIV2.pkg"
sudo installer -pkg AWSCLIV2.pkg -target /
```

インストール後、ターミナルを開き直して確認します。

```bash
aws --version
```

### 4. AWS CLIに認証情報を設定する

アクセスキーを使って、AWS CLIに認証情報を設定します。

Windows:

```powershell
aws configure
```

macOS:

```bash
aws configure
```

入力例:

```text
AWS Access Key ID [None]: 作成したAccess key ID
AWS Secret Access Key [None]: 作成したSecret access key
Default region name [None]: ap-northeast-1
Default output format [None]: json
```

認証確認:

```powershell
aws sts get-caller-identity
```

アカウントIDやIAMユーザーのARNが表示されればOKです。

### 5. Session Manager Pluginをインストールする

SSM Session ManagerでEC2へ接続するには、AWS CLIに加えてSession Manager Pluginが必要です。

Windowsの場合:

1. 以下のURLからインストーラーをダウンロードします。
2. ダウンロードしたインストーラーを実行します。
3. PowerShellを開き直します。

```text
https://s3.amazonaws.com/session-manager-downloads/plugin/latest/windows/SessionManagerPluginSetup.exe
```

macOSの場合:

Intel Mac:

```bash
curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/mac/session-manager-plugin.pkg" -o "session-manager-plugin.pkg"
sudo installer -pkg session-manager-plugin.pkg -target /
sudo ln -s /usr/local/sessionmanagerplugin/bin/session-manager-plugin /usr/local/bin/session-manager-plugin
```

Apple silicon Mac:

```bash
curl "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/mac_arm64/session-manager-plugin.pkg" -o "session-manager-plugin.pkg"
sudo installer -pkg session-manager-plugin.pkg -target /
sudo ln -s /usr/local/sessionmanagerplugin/bin/session-manager-plugin /usr/local/bin/session-manager-plugin
```

インストール後、以下のコマンドで確認します。

```powershell
session-manager-plugin
```

コマンドが見つからない場合は、ターミナルを開き直すか、インストール先がPATHに追加されているか確認してください。

公式ドキュメント:

- Windows: https://docs.aws.amazon.com/systems-manager/latest/userguide/install-plugin-windows.html
- macOS: https://docs.aws.amazon.com/systems-manager/latest/userguide/install-plugin-macos-overview.html

### 6. Terraformをインストールする

Terraformをインストールし、バージョンを確認します。

Windowsの場合:

```powershell
winget install --id Hashicorp.Terraform
```

インストール後、PowerShellを開き直します。

macOSの場合:

Homebrewを使ってインストールします。

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

インストール後、バージョンを確認します。

```bash
terraform version
```

このFreeプランではTerraform `1.14.x` を想定しています。

Terraform公式ドキュメント:

https://developer.hashicorp.com/terraform/install

## 使い方

この `free` フォルダに移動します。

Windows例:

```powershell
cd .\terraform-web-pack\free
```

macOS例:

```bash
cd ./terraform-web-pack/free
```

設定ファイルをコピーします。

Windows:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

macOS:

```bash
cp terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` を開き、必要に応じて設定を変更します。

まずは `project_name` だけ自分用の名前に変えればOKです。

```hcl
project_name = "my-free-web"
```

Terraformを初期化します。

```powershell
terraform init
```

構文を確認します。

```powershell
terraform validate
```

作成予定のリソースを確認します。

```powershell
terraform plan
```

AWSリソースを作成します。

```powershell
terraform apply
```

確認画面で `yes` と入力すると作成が始まります。

## Webページの確認

作成が完了すると、`website_url` が表示されます。

```text
website_url = "http://xxx.xxx.xxx.xxx"
```

このURLをブラウザで開き、ページが表示されれば成功です。

## EC2へ接続する

SSM Session ManagerでEC2へ接続できます。

`terraform apply` 後に表示される `ssm_start_session_command` を実行してください。

```powershell
aws ssm start-session --target i-xxxxxxxxxxxxxxxxx --region ap-northeast-1
```

SSM接続が利用可能になるまで、EC2作成後に数分かかる場合があります。

## 参考料金

以下は2026-05-05時点の参考料金です。

実際の料金は、リージョン、AWSアカウントの無料利用枠・クレジット、利用時間、データ転送量、AWSの料金改定によって変わります。必ずAWS公式料金ページまたはAWS Pricing Calculatorで確認してください。

東京リージョン、`t3.micro`、gp3 8GB、Public IPv4 1個を30日間起動した場合の目安:

| 項目 | 目安 |
| --- | --- |
| EC2 t3.micro | 約 $0.0136/時間 |
| Public IPv4 | $0.005/時間 |
| EBS gp3 8GB | 約 $0.77/月 |
| 合計 | 約 $14〜15/月 + 税 + データ転送料 |

参考:

- EC2料金: https://aws.amazon.com/ec2/pricing/on-demand/
- Public IPv4料金: https://aws.amazon.com/vpc/pricing/
- EBS料金: https://aws.amazon.com/ebs/pricing/
- AWS Pricing Calculator: https://calculator.aws/

## 削除方法

学習・検証が終わったら、必ず削除してください。

```powershell
terraform destroy
```

確認画面で `yes` と入力すると、作成したAWSリソースが削除されます。

EC2、EBS、Public IPv4などの課金を止めるために重要です。

## 注意事項

- このFreeプランは学習・検証向けです。
- HTTPで公開するため、HTTPS通信ではありません。
- EC2のPublic IPは再作成や停止・起動で変わる可能性があります。
- SSHは開けていません。鍵管理も行いません。
- 固定IP、監視、追加ディスク、本番運用向け構成が必要な場合は、カスタマイズまたはStandardプランを検討してください。
