#!/usr/bin/env python3
"""Run one frozen local TLC queue; no network, Git or solver retries."""
import csv
from datetime import datetime, timezone
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time

BASE = Path(__file__).resolve().parent
ROOT = BASE.parents[2]
CACHE = Path.home() / ".cache/licium-tlc-s3"
JAR = CACHE / "tla2tools-1.7.4.jar"
JRE = CACHE / "jre"
RELEASE = "17.0.20.1+1"
MIB = 2**20
FIELDS = "id case gc heap_mib cap_s jdk workers symmetry generated distinct queue depth source wall_s exit disposition".split()
PROGRESS = re.compile(r"^Progress\((\d+)\).*?: ([\d,]+) states generated .*?, ([\d,]+) distinct states found .*?, ([\d,]+) states left on queue\.$", re.M)
FINAL = re.compile(r"^([\d,]+) states generated, ([\d,]+) distinct states found, ([\d,]+) states left on queue\.$", re.M)
DEPTH = re.compile(r"^The depth of the complete state graph search is (\d+)\.$", re.M)


def utc():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def stamp(path, text):
    tmp = path.with_suffix(path.suffix + ".new")
    tmp.write_text(text + "\n")
    tmp.replace(path)


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def verify():
    subprocess.run(["sha256sum", "--quiet", "-c", "cases.sha256"], cwd=BASE, check=True)
    old = ROOT / "model/prepublic-p4-wider"
    for file in (BASE / "cases").glob("*/*"):
        if file.read_bytes() != (old / file.relative_to(BASE)).read_bytes():
            raise ValueError("historical input differs")
    pins = ROOT / "model/prepublic-p4-full14/runs/full14-20261202T0843JST-01/search-tools.sha256"
    for line in pins.read_text().splitlines():
        checksum, path = line.split("  ", 1)
        if digest(CACHE / path.split("/licium-tlc-s3/", 1)[1]) != checksum:
            raise ValueError("tool pin mismatch")
    if f'JAVA_RUNTIME_VERSION="{RELEASE}"' not in (JRE / "release").read_text():
        raise ValueError("runtime version mismatch")


def counts(log):
    complete = FINAL.findall(log)
    if complete:
        n = [x.replace(",", "") for x in complete[-1]]
        depths = DEPTH.findall(log)
        return (*n, depths[-1] if depths else "NA", "final")
    progress = PROGRESS.findall(log)
    if progress:
        depth, *n = progress[-1]
        return (*(x.replace(",", "") for x in n), depth, "last-progress")
    return ("NA", "NA", "NA", "NA", "unreported")


def guard(work):
    available = re.search(r"^MemAvailable:\s+(\d+)", Path("/proc/meminfo").read_text(), re.M)
    if not available or int(available[1]) < 1048576:
        return "memory-guard"
    if shutil.disk_usage(work).free < 3 * 1024 * MIB:
        return "disk-free-guard"
    return ""


def argv(row, work):
    return [
        "bwrap", "--unshare-all", "--die-with-parent", "--hostname", "fixture", "--clearenv",
        "--ro-bind", "/usr", "/usr", "--symlink", "usr/lib", "/lib", "--symlink", "usr/bin", "/bin",
        "--dev", "/dev", "--proc", "/proc", "--tmpfs", "/tmp",
        "--ro-bind", str(JRE), "/jre", "--ro-bind", str(JAR), "/tlc.jar",
        "--ro-bind", str(BASE / "cases" / row["case"]), "/model", "--bind", str(work), "/work",
        "--chdir", "/model", "/usr/bin/timeout", "-k", "3", row["cap_s"],
        "/jre/bin/java", "-Xms32m", "-Xmx" + row["heap_mib"] + "m", "-Xss4m",
        "-XX:+Use" + row["gc"] + "GC", "-XX:ReservedCodeCacheSize=64m",
        "-XX:MaxMetaspaceSize=128m", "-XX:-UseCompressedOops", "-XX:-UseCompressedClassPointers",
        "-XX:ActiveProcessorCount=1", "-XX:+ExitOnOutOfMemoryError", "-XX:ErrorFile=/work/hs_err_pid%p.log",
        "-Djava.io.tmpdir=../work", "-Duser.home=../work", "-Duser.name=fixture", "-jar", "/tlc.jar",
        "-workers", "1", "-fp", "0", "-seed", "1", "-fpmem", "0.1",
        "-metadir", "../work/states", "-config", "N.cfg", "P4Judge.tla",
    ]


def stop_child(proc):
    if proc.poll() is None:
        proc.terminate()
        try:
            proc.wait(5)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait()


def run(row, out):
    out.mkdir()
    stamp(out / "start.utc", utc())
    start = time.monotonic()
    hour, inspect = 3600, 0
    reason, rc = "", "NA"
    for name in ("stdout", "stderr"):
        (out / name).touch()
    with tempfile.TemporaryDirectory(prefix=".scratch-", dir=out) as temp:
        work = Path(temp)
        reason = guard(work)
        args = argv(row, work)
        stamp(out / "jvm-arguments", "\n".join(args[args.index("/jre/bin/java"):]))
        with (out / "samples.tsv").open("w", buffering=1) as samples:
            samples.write("event\tutc\twall_s\tgenerated\tdistinct\tqueue\tdepth\tsource\n")

            def sample(event):
                elapsed = int(time.monotonic()-start)
                values = counts((out / "stdout").read_text(errors="replace"))
                samples.write("\t".join((event, utc(), str(elapsed), *values)) + "\n")

            sample("start")
            if not reason:
                with (out / "stdout").open("ab") as stdout, (out / "stderr").open("ab") as stderr:
                    proc = subprocess.Popen(args, stdout=stdout, stderr=stderr)
                    try:
                        while proc.poll() is None:
                            elapsed = time.monotonic() - start
                            if elapsed >= hour:
                                sample("hour")
                                hour += 3600
                            reason = guard(work)
                            if not reason and elapsed >= inspect:
                                size = subprocess.check_output(["du", "-s", "-k", str(work)], text=True)
                                if int(size.split()[0]) >= 3 * 1024**2:
                                    reason = "scratch-size-guard"
                                inspect = elapsed + 30
                            if reason:
                                stop_child(proc)
                                break
                            try:
                                proc.wait(timeout=5)
                            except subprocess.TimeoutExpired:
                                pass
                        rc = proc.returncode
                    finally:
                        stop_child(proc)
            sample("exit")
        for crash in work.glob("hs_err_pid*.log"):
            shutil.copyfile(crash, out / crash.name)
    elapsed = int(time.monotonic()-start)
    log = (out / "stdout").read_text(errors="replace")
    errors = (out / "stderr").read_text(errors="replace")
    g, n, q, depth, origin = counts(log)
    if re.search(r"^Error: (Invariant|Deadlock|Temporal propert)", log + "\n" + errors, re.M):
        status = "model-failure"
    elif reason:
        status = reason
    elif re.search(r"^Error:", log + "\n" + errors, re.M):
        status = "checker-error"
    elif rc == 0 and origin == "final" and q == "0" and depth != "NA" and "Model checking completed. No error has been found." in log:
        status = "exhausted"
    elif rc == 124:
        status = "timeout"
    elif "SIGSEGV" in log + errors and rc in (134, 139, -6, -11):
        status = "fatal-SIGSEGV"
    else:
        status = "unexpected-stop"
    stamp(out / "end.utc", utc())
    stamp(out / "exit", str(rc))
    stamp(out / "disposition", status)
    row.update(jdk=RELEASE, workers="1", symmetry="none", generated=g, distinct=n, queue=q,
               depth=depth, source=origin, wall_s=str(elapsed), exit=str(rc), disposition=status)


def main():
    batch = sys.argv[1]
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", batch):
        raise ValueError("invalid batch name")
    output = BASE / "runs" / batch
    output.mkdir(parents=True, exist_ok=False)
    stamp(output / "status", "preflight")
    try:
        verify()
        with (BASE / "plan.tsv").open() as plan, (output / "summary.tsv").open("x", buffering=1) as ledger:
            writer = csv.DictWriter(ledger, FIELDS, dialect="excel-tab", lineterminator="\n")
            writer.writeheader()
            for row in csv.DictReader(plan, dialect="excel-tab"):
                stamp(output / "status", "running " + row["id"])
                run(row, output / row["id"])
                writer.writerow(row)
                if row["id"] == "baseline" and (row["disposition"],row["generated"],row["distinct"],row["queue"],row["depth"]) != ("exhausted","203441","68041","0","24"):
                    stamp(output / "status", "stopped baseline mismatch")
                    return 1
                if row["disposition"] not in {"exhausted", "timeout", "fatal-SIGSEGV"}:
                    stamp(output / "status", "stopped " + row["id"] + " " + row["disposition"])
                    return 1
        stamp(output / "status", "finished scheduled rows")
        return 0
    except BaseException as err:
        stamp(output / "status", "interrupted " + type(err).__name__)
        raise


if __name__ == "__main__":
    sys.exit(main())
