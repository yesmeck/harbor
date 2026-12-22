#!/bin/sh
# Harbor per-user Linux installer. Requires Python 3 and an HTTPS connection.
set -eu
command -v python3 >/dev/null 2>&1 || { echo 'Harbor requires python3.' >&2; exit 1; }
exec python3 -c '
import hashlib, json, os, pathlib, platform, shutil, sys, tarfile, tempfile, urllib.request

def fail(message):
    raise RuntimeError(message)

def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "Harbor-installer", "Accept": "application/vnd.github+json"})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()

def main():
    if platform.system() != "Linux" or platform.machine() != "x86_64":
        fail("Only Linux x86_64 is supported.")
    home = pathlib.Path(os.environ["HOME"])
    data = pathlib.Path(os.environ.get("XDG_DATA_HOME", str(home / ".local/share")))
    if not home.is_absolute() or not data.is_absolute():
        fail("HOME and XDG_DATA_HOME must be absolute paths.")
    root = home / ".local/opt/harbor"
    link = home / ".local/bin/harbor"
    desktop = data / "applications/dev.harbor.app.desktop"
    icon = data / "icons/hicolor/256x256/apps/dev.harbor.app.png"
    marker = root / ".harbor-installer"
    if root.is_symlink() or (root.exists() and not marker.is_file()):
        fail("Refusing to replace an unrelated installation: " + str(root))
    if os.path.lexists(link) and (not link.is_symlink() or os.readlink(link) != str(root / "Harbor")):
        fail("Refusing to replace unrelated file: " + str(link))
    for path in (desktop, icon):
        if os.path.lexists(path) and (path.is_symlink() or not marker.is_file()):
            fail("Refusing to replace unrelated file: " + str(path))
    release = json.loads(fetch("https://api.github.com/repos/yesmeck/harbor/releases/latest"))
    name = "Harbor-" + release["tag_name"].removeprefix("v") + "-linux-x86_64.tar.gz"
    asset = next((a for a in release["assets"] if a["name"] == name), None)
    if not asset or not asset.get("digest", "").startswith("sha256:"):
        fail("Release has no SHA-256 digest for Linux x86_64.")
    url = asset["browser_download_url"]
    if not url.startswith("https://github.com/yesmeck/harbor/releases/download/"):
        fail("Unexpected release URL.")
    print("Downloading " + name, flush=True)
    archive = fetch(url)
    if "sha256:" + hashlib.sha256(archive).hexdigest() != asset["digest"]:
        fail("SHA-256 verification failed; installation unchanged.")
    root.parent.mkdir(parents=True, exist_ok=True)
    lock = root.parent / ".harbor-install.lock"
    lock.mkdir()  # Exclusive: another installer must finish first.
    try:
        with tempfile.TemporaryDirectory(prefix=".harbor-stage-", dir=root.parent) as temporary:
            stage = pathlib.Path(temporary)
            package = stage / "release.tar.gz"
            package.write_bytes(archive)
            with tarfile.open(package) as tar:
                for member in tar.getmembers():
                    parts = pathlib.PurePosixPath(member.name).parts
                    if not parts or parts[0] != "Harbor" or ".." in parts or not (member.isfile() or member.isdir()):
                        fail("Unsafe archive entry: " + member.name)
                tar.extractall(stage)
            app = stage / "Harbor"
            if not os.access(app / "Harbor", os.X_OK) or not (app / "nsh/app.json").is_file():
                fail("Incomplete release layout.")
            (app / ".harbor-installer").write_text("Harbor installer v1\n")
            staged_icon = stage / "icon.png"
            shutil.copyfile(app / "dev.harbor.app.png", staged_icon)
            def quote(value):
                return str(value).replace("\\", "\\\\").replace("\"", "\\\"").replace("`", "\\`").replace("$", "\\$").replace("%", "%%")
            if any(c in str(root) for c in "\n\r") or any(c in str(icon) for c in "\n\r"):
                fail("Newlines in install paths are unsupported.")
            staged_desktop = stage / "app.desktop"
            staged_desktop.write_text("[Desktop Entry]\nType=Application\nName=Harbor\nComment=Manage Docker containers\nExec=\"" + quote(root / "Harbor") + "\"\nIcon=dev.harbor.app\nTerminal=false\nCategories=Development;\n")
            staged_link = stage / "link"
            staged_link.symlink_to(root / "Harbor")
            installed, backups = [], []
            try:
                for source, destination in ((app, root), (staged_icon, icon), (staged_desktop, desktop), (staged_link, link)):
                    destination.parent.mkdir(parents=True, exist_ok=True)
                    backup = destination.with_name(destination.name + ".harbor-install-backup")
                    if os.path.lexists(backup):
                        fail("Backup already exists: " + str(backup))
                    if os.path.lexists(destination):
                        destination.rename(backup)
                        backups.append((backup, destination))
                    shutil.move(str(source), str(destination))
                    installed.append(destination)
            except BaseException:
                for path in reversed(installed):
                    if path.is_dir() and not path.is_symlink(): shutil.rmtree(path)
                    else: path.unlink()
                for backup, destination in reversed(backups): backup.rename(destination)
                raise
            for backup, destination in backups:
                if backup.is_dir() and not backup.is_symlink(): shutil.rmtree(backup)
                else: backup.unlink()
    finally:
        lock.rmdir()
    print("Installed " + release["tag_name"] + " to " + str(root))
    print("Launch Harbor from your applications menu or " + str(link))
    if str(link.parent) not in os.environ.get("PATH", "").split(":"):
        print("Add ~/.local/bin to PATH to run harbor from your terminal.")

try:
    main()
except Exception as error:
    print("Harbor install failed: " + str(error), file=sys.stderr)
    sys.exit(1)
'
