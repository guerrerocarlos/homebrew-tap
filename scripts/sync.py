"""Pin public GitHub release assets. Only version, URL and digest fields change."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
PROJECTS = {"drive-speed": "DriveSpeed", "storage-saver-studio": "StorageSaverStudio",
            "NetSpeedMonitor": "NetSpeedMonitor", "iphone-photo-backup": "iPhonePhotosBackup"}


def replace(text, pattern, value):
    result, count = re.subn(pattern, value, text, flags=re.MULTILINE)
    if count != 1:
        raise ValueError(f"Expected one {pattern!r}, got {count}")
    return result


def download(repo, tag, assets, name, directory):
    expected = assets[name]["digest"]
    subprocess.run(["gh", "release", "download", tag, "--repo", repo,
                    "--pattern", name, "--dir", str(directory)], check=True)
    digest = hashlib.sha256((directory / name).read_bytes()).hexdigest()
    if expected != "sha256:" + digest:
        raise ValueError(f"GitHub digest mismatch for {name}")
    return digest


def sync(project, directory, verify):
    repo = f"guerrerocarlos/{project}"
    data = json.loads(subprocess.check_output(["gh", "api", f"repos/{repo}/releases/latest"]))
    tag = data["tag_name"]
    if data["draft"] or data["prerelease"] or not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        raise ValueError(f"Unexpected release: {tag}")
    version = tag[1:]
    assets = {item["name"]: item for item in data["assets"]}
    net = project == "NetSpeedMonitor"
    studio = project == "storage-saver-studio"
    primary = ROOT / ("Casks/netspeedmonitor.rb" if net else f"Formula/{project}.rb")
    text = primary.read_text()
    current = re.search(r'^  version "([^"]+)"$', text, re.M)[1]
    if tuple(map(int, version.split("."))) < tuple(map(int, current.split("."))):
        raise ValueError(f"Refusing downgrade from {current} to {version}")
    if version == current and not verify:
        print(f"{project} {version} is current")
        return
    archive = "NetSpeedMonitor.zip" if net else f"{PROJECTS[project]}-{version}-macos-arm64.tar.gz"
    manifest = "NetSpeedMonitor.sha256" if net else "SHA256SUMS.txt"
    release = f"https://github.com/{repo}/releases/download/{tag}"
    def fetch(name):
        return download(repo, tag, assets, name, directory)

    checksum = fetch(archive)
    manifest_digest = fetch(manifest)
    if studio and version == "1.2.0":
        # The first compressed bundle was added after the original DMG release.
        manifest = archive + ".sha256"
        fetch(manifest)
    lines = (directory / manifest).read_text().splitlines()
    if not any(line.split() == [checksum, archive] for line in lines):
        raise ValueError(f"Release checksum mismatch for {archive}")

    def pin(source, digest):
        source = replace(source, r'^  version ".*"$', f'  version "{version}"')
        return replace(source, r'^  sha256 ".*"$', f'  sha256 "{digest}"')

    text = pin(text, checksum)
    text = replace(text, r'^  url ".*"$', f'  url "{release}/{archive}"')
    if studio:
        bottle = f"storage-saver-studio-{version}.arm64_sequoia.bottle.tar.gz"
        if bottle not in assets:
            raise ValueError(f"Awaiting verified Studio bottle for {tag}")
        text = replace(text, r'^    root_url ".*"$', f'    root_url "{release}"')
        text = replace(text, r'^    sha256 cellar: .*$', f'    sha256 cellar: :any, arm64_sequoia: "{fetch(bottle)}"')
    updates = {primary: text}
    if project in {"drive-speed", "storage-saver-studio"}:
        shortcut = ROOT / f"Casks/{project}-app.rb"
        updates[shortcut] = pin(shortcut.read_text(), manifest_digest)
    for path, content in updates.items():
        if content == path.read_text():
            continue
        if current == version:
            raise ValueError(f"Unexpected change to previously pinned {path.name}")
        path.write_text(content)
    print(f"Verified {project} {version}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", choices=PROJECTS)
    parser.add_argument("--verify", action="store_true", help="Also download and verify the current release")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        sync(args.project, Path(tmp), args.verify)
