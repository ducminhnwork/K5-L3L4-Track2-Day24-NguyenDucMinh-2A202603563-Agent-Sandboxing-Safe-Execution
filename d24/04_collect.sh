#!/usr/bin/env bash
# Gom evidence để gửi Claude viết REPORT.md.   bash d24/04_collect.sh
cd "$(git rev-parse --show-toplevel)"; . d24/common.sh
restore_env
cmp workspace/.env workspace/.env.bak && echo ".env còn nguyên"
git status --ignored submission/ | tail -20
zip -qr d24_evidence.zip submission lab/tickets probes d24 -x '*.pyc' '*/__pycache__/*'
ls -la d24_evidence.zip
echo "→ Chuột phải d24_evidence.zip trong Explorer → Download, rồi gửi vào chat."
