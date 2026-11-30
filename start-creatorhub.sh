#!/bin/sh
# 启动 CreatorHub Web 工作台（本机开发模式，端口 8000）
#
# 必须清掉两类环境变量，否则 python / uvicorn 启动即失败：
#   1) 代理：本机 shell 里的 NO_PROXY 含 [::1]，httpx 会抛
#      InvalidURL: Invalid port: ':1]'
#   2) provider 密钥：ANTHROPIC_AUTH_TOKEN 等会被上游当成不该出现的密钥
set -e
cd "$(dirname "$0")"
mkdir -p /tmp/creatorhub-dsh

# 系统 /usr/bin/python3 在本机是 3.9，CreatorHub 要 3.10+。
# 优先已有 .venv，其次 python3.12 / 3.11 / 3.10，再退回 python3（由 creatorhub.py 自己拒绝过低版本）。
if [ -x .venv/bin/python ]; then
  PY=.venv/bin/python
else
  PY=""
  for cand in python3.12 python3.13 python3.11 python3.10 python3; do
    if command -v "$cand" >/dev/null 2>&1; then
      PY="$cand"
      break
    fi
  done
  if [ -z "$PY" ]; then
    echo "找不到 Python 3.10+。" >&2
    echo "首次请先装 Python 3.10+，然后 ./start.sh 或本脚本。" >&2
    exit 1
  fi
fi

exec env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy \
     -u NO_PROXY -u no_proxy -u ALL_PROXY -u all_proxy -u NODE_USE_ENV_PROXY \
     -u ANTHROPIC_AUTH_TOKEN -u ANTHROPIC_API_KEY \
     -u CLAUDE_CODE_OAUTH_TOKEN \
     -u ARK_API_KEY -u XAI_API_KEY -u GEMINI_API_KEY -u VIDU_API_KEY \
     -u DASHSCOPE_API_KEY -u MINIMAX_API_KEY -u AGNES_API_KEY \
     -u OPENAI_API_KEY -u GOOGLE_APPLICATION_CREDENTIALS \
     "$PY" creatorhub.py --port 8000 --no-open --skip-browser \
     >> /tmp/creatorhub-dsh/web.log 2>&1
