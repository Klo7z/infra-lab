#!/bin/bash
# 用途: 按 tag 发布服务；健康检查失败自动回滚上一版
# 用法: ./scripts/deploy.sh <tag>        日志: /var/log/deploy.log
# 依赖: docker / compose 插件 / curl / awk；脚本自己在项目内定位，不依赖当前目录
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG="/var/log/deploy.log"
APP_CONTAINER="infra-lab-app-1"
HEALTH_URL="http://127.0.0.1/healthz"
TRIES=30

usage() {
    echo "用法: $0 <tag>    例: $0 v1.2"
}

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG"
}

[ $# -lt 1 ] && { usage; exit 2; }
TAG="$1"
cd "$APP_DIR"

PREV=$(docker inspect --format '{{.Config.Image}}' "$APP_CONTAINER" 2>/dev/null | awk -F: '{print $2}' || true)
log "开始发布: $TAG (当前: ${PREV:-无})"

APP_TAG="$TAG" docker compose up -d --build

OK=0
for i in $(seq 1 "$TRIES"); do
    if curl -fsS "$HEALTH_URL" >/dev/null 2>&1; then
        OK=1
        break
    fi
    sleep 1
done

if [ "$OK" -eq 1 ]; then
    log "发布成功: $TAG（第 ${i} 次探测通过）"
    exit 0
fi

log "健康检查失败: $TAG"
if [ -z "$PREV" ]; then
    log "无上一版可回滚，直接退出"
    exit 1
fi

log "回滚到 $PREV"
APP_TAG="$PREV" docker compose up -d
log "回滚完成: $PREV"
exit 1
