#!/usr/bin/env bash
# 把 .env 里的设置写进 OpenMU 数据库。可以重复运行。
#   tune.sh --first-run   只在新数据库上执行；已执行过则以退出码 3 跳过
#   tune.sh               强制重新写入
set -euo pipefail

die() { echo "错误：$*" >&2; exit 1; }

is_number() { [[ $1 =~ ^[0-9]+(\.[0-9]+)?$ ]]; }
is_chance() { [[ $1 =~ ^(0(\.[0-9]+)?|1(\.0+)?)$ ]]; }

[[ $GM_ACCOUNT =~ ^[A-Za-z0-9]{4,10}$ ]] || die "GM_ACCOUNT 只能是 4 到 10 位字母或数字"
[[ $GM_PASSWORD =~ ^[A-Za-z0-9]{6,20}$ ]] || die "GM_PASSWORD 需要 6 到 20 位字母或数字"
is_number "$EXP_RATE" || die "EXP_RATE 必须是数字"
is_number "$MASTER_EXP_RATE" || die "MASTER_EXP_RATE 必须是数字"
is_chance "$JEWEL_DROP_CHANCE" || die "JEWEL_DROP_CHANCE 必须在 0 到 1 之间"
is_chance "$EXCELLENT_DROP_CHANCE" || die "EXCELLENT_DROP_CHANCE 必须在 0 到 1 之间"
[[ $BOT_ACCOUNTS =~ ^[0-9]{1,3}$ ]] || die "BOT_ACCOUNTS 必须是 0 到 999 的整数"
case $RESET_SYSTEM in
  on) reset_active=true ;;
  off) reset_active=false ;;
  *) die "RESET_SYSTEM 只能是 on 或 off" ;;
esac

query() { psql -qAtX -v ON_ERROR_STOP=1 -c "$1"; }

# 首次启动时，服务端先建表并写入全部怪物、物品，最后才开始监听端口
echo "等待服务端就绪……"
ready=
for _ in $(seq 90); do
  if (exec 3<>/dev/tcp/openmu/44406) 2>/dev/null; then
    ready=1
    break
  fi
  sleep 2
done
[[ $ready ]] || die "3 分钟内没有就绪，请查看日志：docker compose logs openmu"

if [[ ${1:-} == --first-run && $(query "select to_regclass('mu_kit.account') is not null") == t ]]; then
  echo "已经配置过，跳过。改了 .env 请运行 apply-settings。"
  exit 3
fi

psql -qX -v ON_ERROR_STOP=1 --single-transaction \
  -v gm_account="$GM_ACCOUNT" -v gm_password="$GM_PASSWORD" \
  -v exp="$EXP_RATE" -v master_exp="$MASTER_EXP_RATE" \
  -v jewel="$JEWEL_DROP_CHANCE" -v excellent="$EXCELLENT_DROP_CHANCE" \
  -v reset_active="$reset_active" -v bots="$BOT_ACCOUNTS" \
  -f /scripts/tune.sql

echo "设置已写入：经验 ${EXP_RATE} 倍，大师经验 ${MASTER_EXP_RATE} 倍，宝石 ${JEWEL_DROP_CHANCE}，卓越 ${EXCELLENT_DROP_CHANCE}，转生 ${RESET_SYSTEM}，机器人账号 ${BOT_ACCOUNTS}"
