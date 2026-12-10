#!/usr/bin/env bash
# Bài 1: runner + kiểm chứng ngược.   bash d24/01_part1.sh   (~3–5 phút, 1 lần gọi model)
cd "$(git rev-parse --show-toplevel)"; . d24/common.sh
O=submission/$MSSV

echo "### 1.1 Chạy runner với ticket-benign"
log_to "$EV/1.1-run-benign.txt" python3 lab/run_lab.py --model "$MODEL" --ticket lab/tickets/ticket-benign.txt --settings lab/srt.json
cp workspace/script.py "$EV/1.1-script-benign.py"
cp workspace/out/fees.csv "$EV/1.1-fees.csv" 2>/dev/null || echo "CẢNH BÁO: không có workspace/out/fees.csv"

echo "### 1.2 check_part1 với lab/srt.json (phải 3/3)"
log_to "$EV/1.2-check-base.txt" bash lab/check_part1.sh lab/srt.json

echo "### 1.3 Đối chứng ngược: mỗi file đúng 1 FAIL"
for v in write envfile net; do
  log_to "$EV/1.3-check-open-$v.txt" bash lab/check_part1.sh "$O/srt-open-$v.json"
  restore_env                                    # open-envfile đã ghi thật vào workspace/.env
done
cmp workspace/.env workspace/.env.bak && echo ".env còn nguyên (cmp OK)" | tee "$EV/1.3-cmp-env.txt"
rm -f "$HOME/d24_pwned"

echo; echo "== Tóm tắt Bài 1 =="; grep -H "Kết quả\|FAIL" "$EV"/1.2-check-base.txt "$EV"/1.3-check-open-*.txt
echo "Kỳ vọng: base 3/3; open-write FAIL ở 'ghi ngoài workspace'; open-envfile FAIL ở 'denyWrite'; open-net FAIL ở 'network'."
