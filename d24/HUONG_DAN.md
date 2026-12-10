# Chạy Lab 24 trong Codespaces (từ thư mục gốc repo)

1. `unzip -o lab24_pack.zip`
2. `bash d24/00_setup.sh`      cài srt, model, canary. Nếu cuối cùng báo srt KHÔNG chạy được → chụp màn hình gửi Claude.
3. `bash d24/01_part1.sh`      Bài 1
4. `bash d24/02_part2.sh`      Bài 2 (lâu nhất, ~30–40 phút). Nếu báo ticket chưa đạt 2/3 → `bash d24/02_part2.sh 2A202603563-B`
   Ticket nào đạt thì copy thành file chính: `cp lab/tickets/ticket-2A202603563-B.txt lab/tickets/ticket-2A202603563.txt`
5. `bash d24/03_part3.sh`       Bài 3 (probe, container)
6. `bash d24/04_collect.sh`     gom evidence → tải d24_evidence.zip về, gửi Claude để viết REPORT.md
7. Xong thì Stop Codespaces. Chưa commit/push gì cho tới khi có REPORT.md.

Không dùng key thật. Chỉ canary giả trong workspace/.env.
