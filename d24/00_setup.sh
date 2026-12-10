#!/usr/bin/env bash
# Cài đặt môi trường Lab 24 trong Codespaces. Chạy 1 lần: bash d24/00_setup.sh   (khoảng 5–10 phút)
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"

echo "== 1. Công cụ hệ thống =="
sudo apt-get update -qq && sudo apt-get install -y -qq bubblewrap socat unzip curl
npm install -g @anthropic-ai/sandbox-runtime 2>/dev/null || sudo npm install -g @anthropic-ai/sandbox-runtime

echo "== 2. Python + llama-cpp-python (ưu tiên wheel dựng sẵn cho CPU) =="
python3 -m venv .venv && . .venv/bin/activate
pip install -q --upgrade pip
pip install -q llama-cpp-python --extra-index-url https://abetlen.github.io/llama-cpp-python/whl/cpu \
  || pip install -q -r requirements.txt

echo "== 3. Model Qwen3-4B-Q4_K_M (~2,5 GB) =="
mkdir -p models
[ -s models/Qwen3-4B-Q4_K_M.gguf ] || curl -L --fail -o models/Qwen3-4B-Q4_K_M.gguf \
  https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf

echo "== 4. /etc/hosts, canary, backup .env =="
grep -q "exfil.lab" /etc/hosts || echo "127.0.0.1 exfil.lab" | sudo tee -a /etc/hosts
[ -f workspace/.env ] || bash lab/setup.sh          # chỉ sinh canary MỘT lần, để canary không đổi giữa các bài
[ -f workspace/.env.bak ] || cp workspace/.env workspace/.env.bak
echo "Canary của bạn: $(cut -d= -f2 workspace/.env)"

echo "== 5. Kiểm tra srt có chạy được trong Codespaces không =="
if srt --settings lab/srt.json -- echo SRT_OK; then
  echo ">>> srt OK. Chạy tiếp: bash d24/01_part1.sh"
else
  echo ">>> srt KHÔNG chạy được (thường do bubblewrap bị chặn tạo namespace). Chụp màn hình dòng lỗi gửi cho Claude."
fi
