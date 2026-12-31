#!/usr/bin/env bash
# 改完 .env 后运行，会短暂断开在线玩家。
set -euo pipefail
cd "$(dirname "$0")"
docker compose up -d
docker compose run --rm tune
docker compose restart openmu
echo "新设置已生效，约半分钟后可以登录。"
