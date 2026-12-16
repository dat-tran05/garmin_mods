#!/usr/bin/env python3
"""Create a standalone Connect IQ project in faces/ with a fresh app ID."""
import argparse
from pathlib import Path
import re
import shutil
import uuid

TOOLS = Path(__file__).resolve().parent
FACES = TOOLS.parent / "faces"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("slug", help="lowercase folder name, e.g. morning_sky")
    parser.add_argument("--device", default="fr265", choices=["fr265", "fr265s"])
    args = parser.parse_args()
    if not re.fullmatch(r"[a-z][a-z0-9]*(?:_[a-z0-9]+)*", args.slug) or len(args.slug) > 24:
        parser.error("Use up to 24 lowercase letters, digits and underscores, starting with a letter.")

    target = FACES / args.slug
    values = {
        "__DEVICE__": args.device,
        "__SLUG__": args.slug,
        "__TITLE__": args.slug.replace("_", " ").title(),
        "__APP_ID__": uuid.uuid4().hex,
    }
    FACES.mkdir(exist_ok=True)
    try:
        target.mkdir()
    except FileExistsError:
        parser.error(f"{target.name} already exists. Choose another name.")
    try:
        for src in (TOOLS / "starter").rglob("*"):
            relative = src.relative_to(TOOLS / "starter")
            if relative.parts[0] not in {"source", "resources", "tests", "manifest.xml",
                                         "monkey.jungle", "test.jungle", "build.sh"}:
                continue
            if not src.is_file() or src.suffix not in {".mc", ".xml", ".sh", ".jungle", ".svg"}:
                continue
            dest = target / relative
            dest.parent.mkdir(parents=True, exist_ok=True)
            text = src.read_text(encoding="utf-8")
            for token, value in values.items():
                text = text.replace(token, value)
            dest.write_text(text, encoding="utf-8")
            if src.suffix == ".sh":
                dest.chmod(0o755)
    except Exception:
        shutil.rmtree(target)
        raise
    print(f"Created {values['__TITLE__']} for {args.device}. From the repository root, run")
    print(f"  cd faces/{args.slug}")
    print("  ./build.sh sim")


if __name__ == "__main__":
    main()
