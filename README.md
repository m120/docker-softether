# 🔐 docker-softether

[![CI](https://github.com/m120/docker-softether/actions/workflows/ci.yml/badge.svg)](https://github.com/m120/docker-softether/actions/workflows/ci.yml)
[![ASH](https://github.com/m120/docker-softether/actions/workflows/ash.yml/badge.svg)](https://github.com/m120/docker-softether/actions/workflows/ash.yml)

**English** | [日本語](README.ja.md)

[SoftEther VPN Server](https://www.softether.org/) in Docker, with Fluentd collecting its logs.

| Component | Version |
| --- | --- |
| 🛡️ SoftEther VPN Server (Stable) | 4.44 Build 9807 |
| 🐧 Ubuntu | 26.04 LTS |
| 📜 Fluentd | 1.20 |
| 💻 Architectures | amd64 / arm64 |

## 🚀 Quick start

Requires Docker with Compose v2.

```bash
git clone https://github.com/m120/docker-softether.git
cd docker-softether
docker compose up -d --build --wait
```

> [!CAUTION]
> The server starts **without an administrator password**. Set one before exposing it to a network:
>
> ```bash
> docker compose exec softether ./vpncmd localhost:443 /SERVER /CMD ServerPasswordSet
> ```

> [!NOTE]
> Building the image means you accept the [SoftEther VPN license](https://github.com/SoftEtherVPN/SoftEtherVPN_Stable/blob/master/LICENSE).

## 🔌 Ports

| Port | Purpose |
| --- | --- |
| 443/tcp | SoftEther VPN (SSL-VPN) and administration |
| 500/udp, 4500/udp | L2TP/IPsec (must also be enabled on the server) |
| 127.0.0.1:24220/tcp | Fluentd monitoring API (local only) |

## ⚙️ Configuration

Set the time zone with `TZ` (default: `Asia/Tokyo`):

```bash
TZ=UTC docker compose up -d
```

## 💾 Data and logs

| Location | Contents |
| --- | --- |
| `softether-data` volume | Server settings, certificates and raw logs |
| `./logs/` | Logs collected by Fluentd, one file per day |

> [!WARNING]
> `docker compose down -v` deletes the volume, including all VPN settings.

### Backup

```bash
docker compose cp softether:/opt/vpnserver/vpn_server.config ./vpn_server.config
```

> [!IMPORTANT]
> `vpn_server.config` contains password hashes and private keys. Keep it out of Git and store it securely.

### Restore

```bash
docker compose stop softether
docker compose cp ./vpn_server.config softether:/opt/vpnserver/vpn_server.config
docker compose start softether
```

### ⬆️ Moving from the 2018 version

The old setup kept settings in an anonymous volume, which the new one does not reuse. **Before updating**, copy the settings out of the old container, then follow [Restore](#restore):

```bash
docker cp <old-container>:/opt/vpnserver/vpn_server.config ./vpn_server.config
```

## 🧰 Task shortcuts

With [Task](https://taskfile.dev/) v3 installed, run `task` to list the shortcuts.

| Command | Action |
| --- | --- |
| `task up` / `task down` | Start / stop |
| `task logs` | Follow logs |
| `task vpncmd` | Open the admin console |
| `task backup` | Save the settings under `./backup/` |

## 🤖 CI and updates

| Mechanism | Role |
| --- | --- |
| CI | Lints, and starts the services on amd64 and arm64 and checks that settings persist |
| [ASH](https://github.com/awslabs/automated-security-helper) | Security scan (CloudFormation and CDK scanners are off) |
| [`actions.lock`](https://docs.github.com/en/actions/concepts/security/workflow-dependency-lockfiles) | Pins GitHub Actions to commits |
| Dependabot | Updates GitHub Actions and container images weekly |

> [!TIP]
> After changing a `uses:` line, regenerate the lockfile:
>
> ```bash
> gh extension install github/gh-actions-lock
> gh actions-lock
> ```

Dependabot does not cover these, so update them by hand:

- **SoftEther**: `SE_TAG`, `SE_DATE` and both `SE_SHA256_*` values in the `Dockerfile`
- **Ubuntu LTS**: both `FROM` lines in the `Dockerfile`
- **ASH**: `ash-version` in `.github/workflows/ash.yml`, to match the SHA in `uses:`
