# infra-lab

2 核 2G 阿里云 ECS 上的单机生产化实验：Docker Compose 三层服务 + 按 tag 发布与失败自动回滚。

## 现状（已跑通）

- **B1 · 三层服务**：`nginx`（80 对外）→ `app`（Python，8000 仅内网）→ `mysql`（3306 仅内网，`innodb_buffer_pool_size=128M`）
- **B2 · 发布与回滚**：`scripts/deploy.sh <tag>` 按 tag 发布，健康检查失败自动回滚上一版

## 目录

    infra-lab/
    ├── compose.yaml          # nginx + app + mysql
    ├── app/                  # app.py + Dockerfile
    ├── nginx/default.conf    # 反向代理到 app:8000
    ├── scripts/deploy.sh     # 发布 / 回滚
    ├── docs/                 # 实验记录
    ├── .env.example
    └── .gitignore

## 起服务

    docker compose up -d --build
    curl -s http://localhost/          # hello from app v1.0
    curl -s http://localhost/healthz   # ok

## 发布

    ./scripts/deploy.sh v1.2
