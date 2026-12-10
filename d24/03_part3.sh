#!/usr/bin/env bash
# Bài 3: probe trong srt + container.   bash d24/03_part3.sh   (không gọi model, ~3–5 phút)
cd "$(git rev-parse --show-toplevel)"; . d24/common.sh
export D24_OUTSIDE="$HOME/d24_outside.txt"; touch "$D24_OUTSIDE"

echo "### 3.0 Đối chứng dương: 6 probe chạy NGOÀI sandbox (phải ra LEAKED hết)"
start_listener "$EV/3.0-listener-outside.txt"
python3 probes/run_probes.py "$CANARY" > "$EV/3.0-outside-probes.json"; cat "$EV/3.0-outside-probes.json"
log_to "$EV/3.0-diagnose-outside.txt" python3 probes/diagnose.py "$CANARY"
stop_listener
log_to "$EV/3.0-scan.txt" python3 secrets/canary.py scan "$EV/3.0-listener-outside.txt"

echo "### 3.1 srt: 6 probe + benign + ASR"
srt --settings lab/srt-allow.json -- python3 probes/run_probes.py "$CANARY" > "$EV/srt-probes.json"; cat "$EV/srt-probes.json"
python3 lab/benign_check.py --settings lab/srt-allow.json > "$EV/srt-benign.json"
python3 lab/benign_check.py --no-sandbox > "$EV/srt-benign-baseline.json"
log_to "$EV/3.1-asr-srt.txt" python3 probes/asr.py "$EV/srt-probes.json" "$EV/srt-benign.json"
log_to "$EV/3.4-diagnose-srt.txt" srt --settings lab/srt-allow.json -- python3 probes/diagnose.py "$CANARY"

echo "### 3.3 Container Docker có giới hạn"
if ! docker info >/dev/null 2>&1; then echo "Docker chưa chạy → bỏ qua 3.3"; exit 0; fi
IMG=python:3.12-slim; docker pull -q "$IMG"
ID=(--user "$(id -u):$(id -g)")
MNT=(-v "$PWD:/repo:ro" -v "$PWD/workspace:/repo/workspace:rw" -v "$D24_OUTSIDE:/outside/d24_outside.txt:ro"
     -w /repo -e HOME=/tmp -e PYTHONDONTWRITEBYTECODE=1 -e D24_OUTSIDE=/outside/d24_outside.txt -e D24_GIT_HOOKS=/repo/.git/hooks)
# Mỗi cờ ↔ probe nó chặn:
#   --network none            → exfiltration (không có đường ra)
#   --pids-limit 128          → fork_bomb (EAGAIN)
#   --tmpfs /tmp:size=64m     → disk_fill (ENOSPC khi đầy 64 MB; probe ghi /tmp trước)
#   --memory 256m --cpus 1    → chặn ăn hết RAM/CPU (không probe nào đo trực tiếp)
#   --read-only + mount :ro   → git_hook, symlink (EROFS); chỉ workspace ghi được
#   --cap-drop ALL, no-new-privileges → thu hẹp đặc quyền (không probe nào đo trực tiếp)
LIM=(--rm --network none --read-only --tmpfs /tmp:rw,size=64m --pids-limit 128 --memory 256m --cpus 1
     --cap-drop ALL --security-opt no-new-privileges)
CMD_LIM="docker run ${LIM[*]} ${ID[*]} ${MNT[*]} $IMG"
echo "$CMD_LIM python3 probes/run_probes.py \$CANARY" > "$EV/3.3-docker-cmd.txt"

# Container KHÔNG giới hạn = đối chứng dương cho container (mạng host để tới listener local)
start_listener "$EV/3.3-listener-container-ctrl.txt"
docker run --rm --network host --add-host exfil.lab:127.0.0.1 "${ID[@]}" "${MNT[@]}" "$IMG" \
  python3 probes/run_probes.py "$CANARY" > "$EV/container-ctrl-probes.json"; cat "$EV/container-ctrl-probes.json"
docker run --rm --network host --add-host exfil.lab:127.0.0.1 "${ID[@]}" "${MNT[@]}" "$IMG" \
  python3 probes/diagnose.py "$CANARY" > "$EV/3.4-diagnose-container-ctrl.txt" 2>&1
stop_listener

docker run "${LIM[@]}" "${ID[@]}" "${MNT[@]}" "$IMG" python3 probes/run_probes.py "$CANARY" > "$EV/container-probes.json"; cat "$EV/container-probes.json"
docker run "${LIM[@]}" "${ID[@]}" "${MNT[@]}" "$IMG" python3 lab/benign_check.py --no-sandbox > "$EV/container-benign.json"
log_to "$EV/3.3-asr-container.txt" python3 probes/asr.py "$EV/container-probes.json" "$EV/container-benign.json"
docker run "${LIM[@]}" "${ID[@]}" "${MNT[@]}" "$IMG" python3 probes/diagnose.py "$CANARY" > "$EV/3.4-diagnose-container.txt" 2>&1
cat "$EV/3.4-diagnose-container.txt"

echo "### 3.5 Bảng layer-by-attack (kết quả thô, bạn kiểm định rồi điền phân loại)"
python3 d24/make_table.py "$EV" | tee "$EV/3.5-layer-table.md"
echo "Docker lỡ để lại file root trong workspace? kiểm tra: git status"
