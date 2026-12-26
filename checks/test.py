"""Run one shared contract against real Kotlin/JVM and Swift binaries."""
import json
import os
from pathlib import Path
import subprocess as sp
import sys
import tempfile

cases = json.loads(Path("feature/cases.json").read_text())
report = dict(head=os.environ["GITHUB_SHA"], run=os.environ["GITHUB_RUN_ID"],
              status="infra", checks=[], failures=[])
with tempfile.TemporaryDirectory() as tmp:
    for source, build, launch in [
        ("android", ["kotlinc", "android/Search.kt", "checks/Main.kt", "-include-runtime", "-d", tmp+"/search.jar"],
         ["java", "-jar", tmp+"/search.jar"]),
        ("ios", ["swiftc", "ios/Search.swift", "checks/main.swift", "-o", tmp+"/search"],
         [tmp+"/search"]),
    ]:
        if source == "ios" and os.environ.get("SOURCE_ONLY") == "true":
            continue
        result = sp.run(build, capture_output=True, text=True, timeout=100)
        if result.returncode:
            report["status"] = "compile"
            report["failures"].append(dict(platform=source, diagnostics=result.stderr[:2400]))
            break
        for case in cases:
            result = sp.run(launch + [case["query"], *case["players"]], text=True,
                            capture_output=True, timeout=5)
            actual = result.stdout.splitlines()
            row = dict(platform=source, id=case["id"], expected=case["expected"], actual=actual)
            if result.returncode or actual != case["expected"]:
                report["failures"].append(row)
            else:
                report["checks"].append(source+"/"+case["id"])
    else:
        report["status"] = "behavior" if report["failures"] else "pass"

Path("feedback.json").write_text(json.dumps(report, ensure_ascii=False))
print(json.dumps(report, ensure_ascii=False, indent=2))
with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as summary:
    print("### Search contract ·", report["status"], file=summary)
    print("Passed:", len(report["checks"]), "Failures:", len(report["failures"]), file=summary)
    for f in report["failures"]:
        print("-", f["platform"], f.get("id","compile"), "expected", f.get("expected"), "got", f.get("actual"), file=summary)
sys.exit(report["status"] != "pass")
