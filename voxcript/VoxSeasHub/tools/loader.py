"""Generate a loader only after obtaining its URL from the project's Luarmor panel."""
import argparse
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def loader(url):
    if not re.fullmatch(r"https://api\.luarmor\.net/files/v4/loaders/[a-f0-9]{32}\.lua", url):
        raise ValueError("Use the full HTTPS v4 URL copied from your Luarmor project.")
    return 'loadstring(game:HttpGet("' + url + '"))()\n'


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--url", required=True, help="actual URL from your project, not an example")
    args = parser.parse_args()
    try:
        code = loader(args.url)
    except ValueError as error:
        parser.error(str(error))
    path = ROOT / "dist" / "Loader.lua"
    path.write_text(code, encoding="utf-8")
    print(path)
