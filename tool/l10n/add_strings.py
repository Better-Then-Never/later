"""Adds strings to the l10n fragments, in all five languages at once.

    py -I tool/l10n/add_strings.py <area> <strings.json>

strings.json:
    {"key": {"description": "...", "placeholders": {...}?,
             "en": "...", "ru": "...", "pl": "...", "de": "...", "es": "..."}}

New keys go at the end of each file (CRLF line ends kept; build_arb sorts
the ARB output). Then run `dart run tool/l10n/build_arb.dart` and
`flutter gen-l10n`.
"""
import json
import sys

area, path = sys.argv[1], sys.argv[2]
strings = json.load(open(path, encoding="utf8"))
root = f"tool/l10n/fragments/{area}"
for lang in ("en", "ru", "pl", "de", "es"):
    file = f"{root}/{lang}.json"
    data = json.load(open(file, encoding="utf8"))
    for key, spec in strings.items():
        data[key] = spec[lang]
        if lang == "en":
            meta = {"description": spec["description"]}
            if "placeholders" in spec:
                meta["placeholders"] = spec["placeholders"]
            data["@" + key] = meta
    text = json.dumps(data, indent=2, ensure_ascii=False)
    open(file, "w", encoding="utf8", newline="").write(text.replace("\n", "\r\n") + "\r\n")
print(f"{len(strings)} keys into {area}")
