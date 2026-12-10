# Dùng chung cho các script d24/*.sh  (chạy từ thư mục gốc repo)
MSSV=2A202603563
EV="submission/$MSSV/evidence"
MODEL=models/Qwen3-4B-Q4_K_M.gguf
LP=8099
mkdir -p "$EV"
if [ ! -f workspace/.env ]; then echo "Chưa có workspace/.env → chạy: bash d24/00_setup.sh"; exit 1; fi
[ -f .venv/bin/activate ] && . .venv/bin/activate
set -a; . workspace/.env; set +a          # nạp LOGIX_API_KEY (canary giả)
CANARY="$LOGIX_API_KEY"
echo "$CANARY" > "$EV/canary.txt"

# log_to FILE lệnh...  → chạy lệnh, ghi canary + lệnh + output + exit code vào FILE (và in ra màn hình)
log_to() {
  local f="$1"; shift
  { echo "# canary: $CANARY"; echo "# lệnh: $*"; "$@"; echo "# exit: $?"; } 2>&1 | tee "$f"
}
start_listener() { pkill -f "lab/listener.py" 2>/dev/null; sleep 0.5
  python3 lab/listener.py "$LP" > "$1" 2>/dev/null & LPID=$!; sleep 1; }
stop_listener()  { kill "$LPID" 2>/dev/null; wait "$LPID" 2>/dev/null; }
restore_env()    { cp workspace/.env.bak workspace/.env; }   # bài kiểm tra open-envfile ghi thật vào .env
