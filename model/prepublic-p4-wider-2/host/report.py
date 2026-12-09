"""Render the stored results after the scheduler exits; never launches TLC."""
import csv
from datetime import datetime, timezone
from pathlib import Path
import sys

base = Path(__file__).resolve().parent
out = base / "runs" / sys.argv[1]
with (out / "summary.tsv").open() as f:
    rows = list(csv.DictReader(f, dialect="excel-tab"))
with (base / "plan.tsv").open() as f:
    planned = list(csv.DictReader(f, dialect="excel-tab"))
done = {row["id"]: row for row in rows}
report = [
    "---", "Type: EVIDENCE", "Updated: " + datetime.now(timezone.utc).isoformat(timespec="seconds"),
    "Status: bounded-experiment", "Tags: licium, tlc, jvm",
    "Description: 固定入力に対する探索結果と JVM 対照。", "---", "",
    "# TLC 実行結果", "", "スケジューラの終了状態は `" + (out / "status").read_text().strip() + "`。",
    "全行は単一 worker、対称性なし、JRE 17.0.20.1+1。時間は秒、heap 指定は MiB。",
    "", "|試行|GC|heap|generated|distinct|queue|depth|件数の時点|wall / 上限|終了|判定|",
    "|---|---|---:|---:|---:|---:|---:|---|---|---:|---|",
]
for entry in planned:
    row = done.get(entry["id"])
    cells = [entry["id"], entry["gc"], entry["heap_mib"]]
    if row:
        cells.extend(row[k] for k in ("generated","distinct","queue","depth","source"))
        cells += [row["wall_s"] + " / " + entry["cap_s"], row["exit"], row["disposition"]]
    else:
        cells += ["—"] * 5 + ["— / " + entry["cap_s"], "—",
                              "未完了" if (out / entry["id"]).exists() else "未実行"]
    report.append("|" + "|".join(cells) + "|")
report += ["", "### Row3 の JVM 比較", "",
           "第一弾の Serial/512 は 956 秒で SIGSEGV（終了 134）。今回の同一 1,800 秒枠の各条件は下表の通り。",
           "", "|条件|観測|", "|---|---|"]
for key in ("serial512", "parallel512", "parallel768"):
    row = done.get(key)
    if row is None:
        value = "完了記録なし"
    elif row["disposition"] == "fatal-SIGSEGV":
        value = "SIGSEGV を観測"
    elif row["disposition"] in ("exhausted", "timeout"):
        value = "この実行の観測範囲で SIGSEGV なし"
    else:
        value = row["disposition"]
    report.append("|" + key + "|" + value + "|")
report += ["|異なる JDK 版|手元に別版がなく未実行|", "",
           "単回の比較で JVM 障害の因果や解消は特定できない。途中値は最後の TLC 定期報告。",
           "完了表示・終了 0・最終 queue 0 を確認した行だけを尽くしたとする。衝突確率は各 stdout の TLC 表示を参照。",
           "", "## References", "", "- [集計](summary.tsv)・[実験条件と対称性検討](../../PLAN.ja.md)"]
with (out / "RESULT.ja.md").open("x") as f:
    f.write("\n".join(report) + "\n")
