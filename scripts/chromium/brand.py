#!/usr/bin/env python3
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

"""Renames the product in Chromium's user-visible strings.

The product name in Chromium's UI is literal text in the *_chromium_strings
files, so it cannot be set from the build configuration. Translations are keyed
by a hash of the English text, so the translation files are re-keyed to match;
otherwise every renamed string would fall back to English.

The name comes from PRODUCT_SHORTNAME in chrome/app/theme/chromium/BRANDING,
which src/chromium/patches sets.

usage: brand.py <chromium-src>
       brand.py <chromium-src> --list     (prints the files this script owns)
"""

import re
import sys
from pathlib import Path

# (grd file to read message ids from, files whose text is renamed)
STRING_FILES = [
    (
        "chrome/app/chromium_strings.grd",
        ["chrome/app/chromium_strings.grd", "chrome/app/settings_chromium_strings.grdp"],
    ),
    (
        "components/components_chromium_strings.grd",
        ["components/components_chromium_strings.grd"],
    ),
    (
        "extensions/strings/extensions_strings.grd",
        ["extensions/strings/extensions_chromium_strings.grdp"],
    ),
]

# "Chromium" stays where it names the open source project rather than the
# product: the copyright holder, ChromiumOS, and the link to chromium.org.
RENAME = re.compile(
    r'The Chromium Authors|Chromium ?OS|Chromium(?=<ph name="END_LINK_CHROMIUM")|(\bChromium\b)'
)
TRANSLATION = re.compile(r'(<translation id=")(\d+)("[^>]*>)(.*?)(</translation>)', re.DOTALL)


def rename(text, name):
    return RENAME.sub(lambda m: name if m.group(1) else m.group(0), text)


def message_ids(grd):
    from grit import grd_reader

    root = grd_reader.Parse(str(grd), skip_validation_checks=True)
    return [
        clique.GetId()
        for node in root.Preorder()
        if node.name == "message"
        for clique in node.GetCliques()
    ]


def translation_files(grd):
    return [grd.parent / path for path in re.findall(r'<file path="([^"]+\.xtb)"', grd.read_text())]


def main():
    src = Path(sys.argv[1])

    if sys.argv[2:] == ["--list"]:
        for grd, text_files in STRING_FILES:
            for path in text_files + [str(p.relative_to(src)) for p in translation_files(src / grd)]:
                print(path)
        return

    branding = (src / "chrome/app/theme/chromium/BRANDING").read_text()
    name = re.search(r"^PRODUCT_SHORTNAME=(.+)$", branding, re.MULTILINE).group(1)
    if name == "Chromium":
        sys.exit("BRANDING still says Chromium; apply the patches first")

    sys.path.insert(0, str(src / "tools" / "grit"))
    renamed = 0
    for grd, text_files in STRING_FILES:
        before = message_ids(src / grd)
        for path in text_files:
            file = src / path
            file.write_text(rename(file.read_text(), name))
        after = message_ids(src / grd)
        if len(before) != len(after):
            sys.exit(f"{grd}: message count changed while renaming")

        new_ids = {old: new for old, new in zip(before, after) if old != new}
        renamed += len(new_ids)

        def rekey(match):
            start, old, attrs, text, end = match.groups()
            if old not in new_ids:
                return match.group(0)
            return start + new_ids[old] + attrs + rename(text, name) + end

        for xtb in translation_files(src / grd):
            xtb.write_text(TRANSLATION.sub(rekey, xtb.read_text()))

    print(f"Renamed the product to {name} in {renamed} strings")


if __name__ == "__main__":
    main()
