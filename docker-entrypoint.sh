#!/bin/sh
set -eu

# SoftEther は設定とログを実行ファイルと同じ場所に書く。
# ボリュームに残った古いバイナリがイメージ更新後も使われ続けないよう、起動ごとに上書きする
cp -f /usr/local/lib/softether/* /opt/vpnserver/

# execsvc の親プロセスは SIGTERM を子へ伝えず、PID 1 では無視する。
# そのままでは docker stop が強制終了になり未保存の設定が失われるため、stop コマンドで止める
trap './vpnserver stop' TERM INT

./vpnserver execsvc &
server=$!

# trap の実行で wait が中断されるため、終了まで待ち直す
while kill -0 "$server" 2>/dev/null; do
  wait "$server" || true
done
