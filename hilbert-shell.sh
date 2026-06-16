#!/bin/bash

set -e

# 加载环境变量
if [ -f .env ]; then
    source .env
else
    echo "❌ .env not found"
    exit 1
fi

USER=${MY_NAME:-hilbert}
HOST=${MY_HOST:-127.0.0.1}
PORT=${MY_PORT:-8022}
SSH_X11=${MY_SSH_X11:-0}

SSH_OPTS=(-o StrictHostKeyChecking=accept-new -p ${PORT})
if [ "${SSH_X11}" = "1" ]; then
    SSH_OPTS=(-X "${SSH_OPTS[@]}")
fi

# 参数判断
if [ $# -eq 0 ]; then
    echo "🚀 login to rk3588-dev shell"
    echo "   user: $USER"
    echo "   host: $HOST:$PORT"
    echo ""
else
    echo "⚙ executing command in rk3588-dev:"
    echo "   $@"
    echo ""
fi

# 连接前检查 ssh 是否可达
nc -z ${HOST} ${PORT} >/dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "❌ SSH port not reachable: ${HOST}:${PORT}"
    exit 2
fi

# SSH连接
if command -v sshpass >/dev/null 2>&1; then
    sshpass -p "${MY_PWD:-1}" ssh "${SSH_OPTS[@]}" ${USER}@${HOST} "$@"
else
    ssh "${SSH_OPTS[@]}" ${USER}@${HOST} "$@"
fi
