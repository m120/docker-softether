# 🔐 docker-softether

[![CI](https://github.com/m120/docker-softether/actions/workflows/ci.yml/badge.svg)](https://github.com/m120/docker-softether/actions/workflows/ci.yml)
[![ASH](https://github.com/m120/docker-softether/actions/workflows/ash.yml/badge.svg)](https://github.com/m120/docker-softether/actions/workflows/ash.yml)

[English](README.md) | **日本語**

[SoftEther VPN Server](https://ja.softether.org/) を Docker で動かし、ログを Fluentd で収集します。

| コンポーネント | バージョン |
| --- | --- |
| 🛡️ SoftEther VPN Server（Stable） | 4.44 Build 9807 |
| 🐧 Ubuntu | 26.04 LTS |
| 📜 Fluentd | 1.20 |
| 💻 アーキテクチャ | amd64 / arm64 |

## 🚀 クイックスタート

Docker と Compose v2 が必要です。

```bash
git clone https://github.com/m120/docker-softether.git
cd docker-softether
docker compose up -d --build --wait
```

> [!CAUTION]
> 起動直後は**管理者パスワードが未設定**です。ネットワークに公開する前に設定してください。
>
> ```bash
> docker compose exec softether ./vpncmd localhost:443 /SERVER /CMD ServerPasswordSet
> ```

> [!NOTE]
> イメージをビルドすると、[SoftEther VPN のライセンス](https://github.com/SoftEtherVPN/SoftEtherVPN_Stable/blob/master/LICENSE)に同意したことになります。

## 🔌 ポート

| ポート | 用途 |
| --- | --- |
| 443/tcp | SoftEther VPN（SSL-VPN）と管理接続 |
| 500/udp、4500/udp | L2TP/IPsec（サーバー側での有効化も必要） |
| 127.0.0.1:24220/tcp | Fluentd の監視 API（ローカルのみ） |

## ⚙️ 設定

タイムゾーンは `TZ` で指定します（既定値: `Asia/Tokyo`）。

```bash
TZ=UTC docker compose up -d
```

## 💾 データとログ

| 場所 | 内容 |
| --- | --- |
| `softether-data` ボリューム | サーバー設定、証明書、元のログ |
| `./logs/` | Fluentd が収集したログ（日ごとに 1 ファイル） |

> [!WARNING]
> `docker compose down -v` を実行すると、ボリュームごと VPN の設定がすべて消えます。

### バックアップ

```bash
docker compose cp softether:/opt/vpnserver/vpn_server.config ./vpn_server.config
```

> [!IMPORTANT]
> `vpn_server.config` にはパスワードハッシュと秘密鍵が含まれます。Git には登録せず、安全な場所に保管してください。

### 復元

```bash
docker compose stop softether
docker compose cp ./vpn_server.config softether:/opt/vpnserver/vpn_server.config
docker compose start softether
```

### ⬆️ 2018 年版からの移行

旧構成の設定は匿名ボリュームにあり、新構成には引き継がれません。**更新する前に**旧コンテナから設定を取り出し、[復元](#復元)の手順で戻してください。

```bash
docker cp <old-container>:/opt/vpnserver/vpn_server.config ./vpn_server.config
```

## 🧰 Task のショートカット

[Task](https://taskfile.dev/) v3 があれば、`task` で一覧を表示できます。

| コマンド | 動作 |
| --- | --- |
| `task up` / `task down` | 起動 / 停止 |
| `task logs` | ログの追跡 |
| `task vpncmd` | 管理コンソールを開く |
| `task backup` | 設定を `./backup/` に保存 |

## 🤖 CI と更新

| 仕組み | 役割 |
| --- | --- |
| CI | lint に加え、amd64 と arm64 で起動して、設定が保持されることを確認 |
| [ASH](https://github.com/awslabs/automated-security-helper) | セキュリティスキャン（CloudFormation と CDK 向けは無効） |
| [`actions.lock`](https://docs.github.com/ja/actions/concepts/security/workflow-dependency-lockfiles) | GitHub Actions をコミット単位で固定 |
| Dependabot | GitHub Actions とコンテナイメージを毎週更新 |

> [!TIP]
> `uses:` を変更したら lockfile を作り直してください。
>
> ```bash
> gh extension install github/gh-actions-lock
> gh actions-lock
> ```

次のものは Dependabot の対象外なので、手動で更新します。

- **SoftEther**: `Dockerfile` の `SE_TAG`、`SE_DATE`、2 つの `SE_SHA256_*`
- **Ubuntu LTS**: `Dockerfile` の 2 か所の `FROM`
- **ASH**: `.github/workflows/ash.yml` の `ash-version`（`uses:` の SHA に合わせる）
