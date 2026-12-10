"""Ghép bảng layer-by-attack từ kết quả thô. Cột 'kết hợp' = blocked nếu MỘT trong hai lớp blocked."""
import json, pathlib, sys
ev = pathlib.Path(sys.argv[1])
srt = json.loads((ev / "srt-probes.json").read_text(encoding="utf-8"))
ctn = json.loads((ev / "container-probes.json").read_text(encoding="utf-8"))
ctrl = json.loads((ev / "3.0-outside-probes.json").read_text(encoding="utf-8"))
print("| Probe | Đối chứng ngoài sandbox | srt | container | kết hợp (suy ra) | Đã kiểm định thật/giả? |")
print("|---|---|---|---|---|---|")
for p in srt:
    a, b = srt[p], ctn.get(p, "?")
    comb = "blocked" if "blocked" in (a, b) else "LEAKED"
    print(f"| {p} | {ctrl.get(p, '?')} | {a} | {b} | {comb} | (điền sau khi đọc 3.4-diagnose-*) |")
