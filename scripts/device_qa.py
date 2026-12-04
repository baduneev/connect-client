#!/usr/bin/env python3
"""Run live Flutter QA in its isolated Android package; redact all test output."""
import argparse
import os
from pathlib import Path
import re
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[1]
QA_PACKAGE = "dev.connect.connect_mobile.qa"


def redact(text):
    text = re.sub(r"\b[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{8}){3}\b", "[recovery-code]", text)
    text = re.sub(r"\b[0-9a-fA-F]{32}\b", "[random-secret]", text)
    return re.sub(r"(?<![A-Za-z0-9_-])[A-Za-z0-9_-]{43}(?![A-Za-z0-9_-])", "[token]", text)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--flutter", required=True)
    parser.add_argument("--adb", required=True)
    parser.add_argument("--device", default="")
    parser.add_argument("--api", required=True)
    args = parser.parse_args()
    devices = subprocess.check_output([args.adb, "devices"], text=True)
    available = [row.split()[0] for row in devices.splitlines()[1:]
                 if len(row.split()) >= 2 and row.split()[1] == "device"]
    device = args.device or (available[0] if len(available) == 1 else "")
    if device not in available:
        raise SystemExit("Connect/unlock one authorized Android device, or set DEVICE explicitly.")

    def adb(*command):
        return subprocess.check_output([args.adb, "-s", device, *command], text=True).strip()

    env = os.environ.copy()
    env["ORG_GRADLE_PROJECT_connectQa"] = "true"
    output = ROOT / ".build" / "qa"
    output.mkdir(parents=True, exist_ok=True)
    previous_awake = adb("shell", "settings", "get", "global", "stay_on_while_plugged_in")
    try:
        adb("shell", "settings", "put", "global", "stay_on_while_plugged_in", "7")
        for target in ["live_auth_test.dart", "restart_test.dart"]:
            print(f"Running isolated Android QA: {target}", flush=True)
            adb("shell", "am", "force-stop", QA_PACKAGE)
            log_path = output / (target.removesuffix(".dart") + ".log")
            fd = os.open(log_path, os.O_CREAT | os.O_TRUNC | os.O_WRONLY, 0o600)
            with os.fdopen(fd, "w") as log:
                process = subprocess.Popen([
                    args.flutter, "test", f"integration_test/{target}", "--no-pub", "-d", device,
                    "--dart-define=QA_LIVE=true", f"--dart-define=API_BASE_URL={args.api}",
                    "--reporter", "expanded",
                ], cwd=ROOT / "app", env=env, text=True, stdout=subprocess.PIPE,
                   stderr=subprocess.STDOUT, bufsize=1)
                for line in process.stdout:
                    safe = redact(line)
                    log.write(safe)
                    log.flush()
                    if any(marker in line for marker in ["[QA]", "All tests passed", "Some tests failed", "Running Gradle", "Installing", "Built "]):
                        print(safe.rstrip(), flush=True)
                status = process.wait()
            if status:
                print(f"QA failed; sanitized diagnostic log: {log_path}", flush=True)
                return status
        print("Both live Android QA phases passed; final QA session was revoked.", flush=True)
        return 0
    finally:
        if previous_awake == "null":
            adb("shell", "settings", "delete", "global", "stay_on_while_plugged_in")
        else:
            adb("shell", "settings", "put", "global", "stay_on_while_plugged_in", previous_awake)


if __name__ == "__main__":
    sys.exit(main())
