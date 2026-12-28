#!/usr/bin/env python3
"""The "What's new" fragments in changes/*.json (see changes/README.md).

  validate  checks the fragments (every pull request)
  released  fails while fragments are left (the pull request into main)
  bundle    turns them into one announcement in whats_new.dart and both ARB
            files and deletes them; run flutter gen-l10n afterwards
"""
import argparse
import json
import re
import sys
from pathlib import Path

LANGUAGES = ("en", "de")
MAX_HIGHLIGHTS = 8
DART = "lib/features/whats_new/whats_new.dart"
ARB = "lib/l10n/app_{}.arb"
ANCHOR = "List<ChangelogEntry> changelog(AppLocalizations l) => [\n"


class FragmentError(Exception):
    pass


def _check_text(where, text):
    if not isinstance(text, str) or not text.strip():
        raise FragmentError(f"{where}: missing text")
    # One line each: the lines of a message are the items of an announcement.
    # Braces would be placeholders in an ARB message.
    if any(c in text for c in "\n\r{}"):
        raise FragmentError(f"{where}: one line without {{ or }}")


def load(root):
    """The fragments, sorted by file name."""
    fragments = []
    for path in sorted((root / "changes").glob("*.json")):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except ValueError as e:
            raise FragmentError(f"{path.name}: {e}") from e
        if not isinstance(data, dict):
            raise FragmentError(f"{path.name}: not an object")
        unknown = set(data) - {"icon", "highlight", *LANGUAGES}
        if unknown:
            raise FragmentError(f"{path.name}: unknown keys {sorted(unknown)}")
        if not re.fullmatch(r"[a-z][a-z0-9_]*", str(data.get("icon", ""))):
            raise FragmentError(f"{path.name}: icon must be the name of a Material icon")
        if not isinstance(data.get("highlight", True), bool):
            raise FragmentError(f"{path.name}: highlight must be true or false")
        for language in LANGUAGES:
            _check_text(f"{path.name} ({language})", data.get(language))
        fragments.append({**data, "path": path})
    return fragments


def bundle(root, titles):
    """Writes the fragments as the newest announcement; returns its id."""
    fragments = load(root)
    if not fragments:
        raise FragmentError("no fragments in changes/")
    for language in LANGUAGES:
        _check_text(f"title ({language})", titles[language])
    dart_path = root / DART
    dart = dart_path.read_text(encoding="utf-8")
    ids = [int(i) for i in re.findall(r"^        id: (\d+),", dart, re.M)]
    if not ids or ANCHOR not in dart:
        raise FragmentError(f"{DART}: the changelog list was not found")
    number = max(ids) + 1

    wanted = [f for f in fragments if f.get("highlight", True)]
    highlights = wanted[:MAX_HIGHLIGHTS] or fragments[:1]
    more = [f for f in fragments if f not in highlights]

    def items(key, entries):
        icons = "".join(f"          Icons.{f['icon']},\n" for f in entries)
        return f"_items(l.{key}, const [\n{icons}        ])"

    key = f"whatsNew{number}"
    entry = (
        "      (\n"
        f"        id: {number},\n"
        f"        title: l.{key}Title,\n"
        f"        items: {items(key, highlights)},\n"
        f"        more: {items(key + 'More', more) if more else 'const []'},\n"
        "      ),\n"
    )

    changed = {dart_path: dart.replace(ANCHOR, ANCHOR + entry, 1)}
    for language in LANGUAGES:
        messages = {f"{key}Title": titles[language], key: "\n".join(f[language] for f in highlights)}
        if more:
            messages[f"{key}More"] = "\n".join(f[language] for f in more)
        # Appended as text: rewriting the JSON would reformat the whole file.
        path = root / ARB.format(language)
        arb = path.read_text(encoding="utf-8").rstrip()
        if not arb.endswith("}"):
            raise FragmentError(f"{path.name}: unexpected end")
        added = ",\n".join(f"  {json.dumps(k)}: {json.dumps(v, ensure_ascii=False)}" for k, v in messages.items())
        text = f"{arb[:-1].rstrip()},\n{added}\n}}\n"
        json.loads(text)
        changed[path] = text

    for path, text in changed.items():
        path.write_text(text, encoding="utf-8")
    for fragment in fragments:
        fragment["path"].unlink()
    return number


def main(argv=None, root=Path(__file__).resolve().parents[2]):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("validate")
    commands.add_parser("released")
    bundler = commands.add_parser("bundle")
    for language in LANGUAGES:
        bundler.add_argument(f"--title-{language}", required=True)
    args = parser.parse_args(argv)
    try:
        if args.command == "bundle":
            number = bundle(root, {language: getattr(args, f"title_{language}") for language in LANGUAGES})
            print(f"Announcement {number} written. Now run: flutter gen-l10n")
            return 0
        fragments = load(root)
        if args.command == "released" and fragments:
            names = ", ".join(f["path"].name for f in fragments)
            raise FragmentError(f"not bundled yet: {names} (see changes/README.md)")
        print(f"{len(fragments)} fragment(s) fine")
        return 0
    except FragmentError as e:
        print(f"::error::{e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
