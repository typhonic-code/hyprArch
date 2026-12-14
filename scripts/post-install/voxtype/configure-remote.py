"""Install the dedicated keyd profile or migrate its existing button mappings."""

import os
from pathlib import Path
import re
import shutil
import sys
import tempfile


def sections(lines):
    section = ""
    for index, line in enumerate(lines):
        value = line.strip()
        if value.startswith("[") and value.endswith("]"):
            section = value[1:-1]
        elif value and not value.startswith("#"):
            yield index, section, value


def configure(directory, template):
    remote = "248a:8266"
    matches = []
    directory.mkdir(exist_ok=True)
    for path in directory.glob("*.conf"):
        lines = path.read_bytes().decode().splitlines(keepends=True)
        ids = [value for _, section, value in sections(lines) if section == "ids"]
        if remote in ids:
            if ids != [remote] or path.is_symlink():
                sys.exit(f"Review {path}: the remote needs a dedicated device profile.")
            matches.append((path, lines))
    if len(matches) > 1:
        sys.exit("Multiple profiles select the remote: " + ", ".join(str(p) for p, _ in matches))
    if not matches:
        target = directory / "voxtype-remote.conf"
        with target.open("xb") as output:
            output.write(template.read_bytes())
        return

    path, lines = matches[0]
    wanted = {"volumeup": "M-d", "volumedown": "enter"}
    original = "".join(lines)
    for index, section, value in sections(lines):
        key, sep, action = value.partition("=")
        key = key.strip()
        if section == "main" and sep and key in wanted:
            target = wanted.pop(key)
            if action.strip() != target:
                lines[index] = re.sub(r"(=\s*)\S.*?(\s*)$", lambda m: m[1] + target + m[2],
                                      lines[index], count=1, flags=re.DOTALL)
    if wanted:
        headers = [i for i, line in enumerate(lines) if line.strip() == "[main]"]
        if headers:
            at = headers[0] + 1
        else:
            lines.append("\n[main]\n")
            at = len(lines)
        if not lines[at - 1].endswith("\n"):
            lines[at - 1] += "\n"
        lines[at:at] = [f"{key} = {action}\n" for key, action in wanted.items()]
    updated = "".join(lines)
    if updated == original:
        return
    with tempfile.NamedTemporaryFile(dir=directory, prefix=path.name + ".bak.", delete=False) as backup:
        shutil.copy2(path, backup.name)
    print(f"Saved {backup.name}")
    with tempfile.NamedTemporaryFile(dir=directory, delete=False) as temp:
        temp.write(updated.encode())
    shutil.copymode(path, temp.name)
    os.replace(temp.name, path)


if __name__ == "__main__":
    configure(Path(sys.argv[1]), Path(sys.argv[2]))
