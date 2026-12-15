# 01 · 发布与回滚（deploy.sh）

日期：2026-12-15 ｜ 环境：阿里云 ECS 2核2G · Ubuntu · Docker 29 / Compose 2.40

## 机制

scripts/deploy.sh <tag>：记下当前在跑的 tag（docker inspect）→ APP_TAG=<tag> docker compose up -d --build → 最多 30 次探测 /healthz → 失败则 APP_TAG=<上一版> docker compose up -d 回滚。

## 实测记录

| 项目 | 结果 |
|---|---|
| 正常发布 | ./deploy.sh v1.2 → 第 2 次探测通过，curl / 返回 hello from app v1.2 |
| 坏版本回滚 | 临时把 app.py 的 send_response(200) 改成 500 → ./deploy.sh vbad → 30 次探测失败 → 自动回滚 v1.2，exit=1 |
| 耗时 | 14:11:53 开始 → 14:12:35 判定失败（42s）→ 14:12:47 回滚完成（+12s） |

    [2026-12-15 14:11:53] 开始发布: vbad (当前: v1.2)
    [2026-12-15 14:12:35] 健康检查失败: vbad
    [2026-12-15 14:12:35] 回滚到 v1.2
    [2026-12-15 14:12:47] 回滚完成: v1.2
