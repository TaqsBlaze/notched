#!/usr/bin/python3
"""Install the Firefox native host into the current user's directories."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--notch-only", action="store_true", help="Disable separate KDE popups/history for Firefox and the bridge")
parser.add_argument("--restore-system-notifications", action="store_true", help="Restore the notification settings saved by --notch-only")
args = parser.parse_args()
source = Path(__file__).resolve().parent
host_dir = Path.home() / ".local/share/notched/browser-bridge"
host_dir.mkdir(parents=True, exist_ok=True)
shutil.copy2(source / "native/host.py", host_dir / "host.py")
shutil.copy2(source / "linkedin.svg", host_dir / "linkedin.svg")
(host_dir / "host.py").chmod(0o755)
manifest_dir = Path.home() / ".mozilla/native-messaging-hosts"
manifest_dir.mkdir(parents=True, exist_ok=True)
manifest = {"name": "org.kde.notched.browser", "description": "Notched LinkedIn unread badge bridge",
            "path": str(host_dir / "host.py"), "type": "stdio",
            "allowed_extensions": ["browser-bridge@notched.local"]}
(manifest_dir / "org.kde.notched.browser.json").write_text(json.dumps(manifest, indent=2) + "\n")
print(f"Installed native host: {host_dir}")
print(f"In Firefox, open about:debugging#/runtime/this-firefox and load: {source / 'manifest.json'}")

application_dir = Path.home() / ".local/share/applications"
application_dir.mkdir(parents=True, exist_ok=True)
(application_dir / "org.kde.notched.browser.desktop").write_text(
    "[Desktop Entry]\nType=Application\nName=Notched Browser\nNoDisplay=true\n"
    f"Icon={host_dir / 'linkedin.svg'}\nExec=firefox-esr https://www.linkedin.com/\n")
backup = host_dir / "notification-settings.json"
if args.restore_system_notifications:
    if backup.exists():
        for app, values in json.loads(backup.read_text()).items():
            for key, value in values.items():
                command = ["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "Applications", "--group", app, "--key", key]
                subprocess.run(command + (["--delete"] if value == "__unset__" else [value]), check=True)
        print("Restored the previous KDE notification settings.")
elif args.notch_only:
    applications = ["firefox", "firefox-esr", "org.kde.notched.browser"]
    if not backup.exists():
        values = {app: {key: subprocess.check_output(["kreadconfig6", "--file", "plasmanotifyrc", "--group", "Applications", "--group", app, "--key", key, "--default", "__unset__"], text=True).strip()
                       for key in ["ShowPopups", "ShowInHistory"]} for app in applications}
        backup.write_text(json.dumps(values, indent=2) + "\n")
    for app in applications:
        for key in ["ShowPopups", "ShowInHistory"]:
            subprocess.run(["kwriteconfig6", "--file", "plasmanotifyrc", "--group", "Applications", "--group", app, "--key", key, "false"], check=True)
    print("Firefox and bridge notifications will appear only in Notched. Reload Plasma to apply.")
