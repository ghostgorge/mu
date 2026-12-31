#!/usr/bin/env bash
# 启动服务器。第一次运行会先生成 .env 让你填密码。
set -euo pipefail
cd "$(dirname "$0")"

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "已生成 .env，请填好 ADMIN_PASSWORD 和 GM_PASSWORD，再运行一次 ./start.sh"
  exit 0
fi

docker compose up -d
code=0
docker compose run --rm tune --first-run || code=$?
case $code in
  0) docker compose restart openmu ;;
  3) ;;
  *) exit "$code" ;;
esac
echo "启动完成，约半分钟后可以登录。网页后台：http://localhost:8088"
