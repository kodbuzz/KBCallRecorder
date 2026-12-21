#!/usr/bin/env python3
"""KB Call Recorder fork: show the fork's name instead of "ShizuCallRecorder" in app texts
that name the running app (all languages, including ones added later by translators).

Run from the repository root after the patches are applied (kb/sync.sh does this).
Texts about the original project are left as they are on purpose: the original author's
own story (sponsor_body), the suggestion to tell others about ShizuCallRecorder
(sponsor_way_share_description), the license link and the fork attribution sentence.
"""
import glob
import re

FORK_NAME = "KB Call Recorder"
KEYS = [
    "disclaimer_title",
    "general_system_limitation_message",
    "sponsor_days_used",
    "sponsor_notification_call_to_action_title",
]
PATTERN = re.compile(r'(<string name="(?:%s)"[^>]*>)(.*?)(</string>)' % "|".join(KEYS), re.S)

total = 0
for path in sorted(glob.glob("app/src/main/res/values*/strings.xml")):
    with open(path, encoding="utf-8") as f:
        text = f.read()
    count = 0

    def rename(match):
        global count
        body = match.group(2)
        count += body.count("ShizuCallRecorder")
        return match.group(1) + body.replace("ShizuCallRecorder", FORK_NAME) + match.group(3)

    new = PATTERN.sub(rename, text)
    if new != text:
        with open(path, "w", encoding="utf-8") as f:
            f.write(new)
        total += count
print(f"rename-strings: replaced {total} occurrence(s)")
