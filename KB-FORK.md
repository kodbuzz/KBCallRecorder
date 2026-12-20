# KB Call Recorder (unofficial fork of ShizuCallRecorder)

This software is a fork of ShizuCallRecorder, available at https://github.com/kitsumed/ShizuCallRecorder.

KB Call Recorder is maintained by kodbuzz, mainly for personal use: it follows upstream's `main`
branch, so fixes that are not in an upstream release yet can be used. It is **not** made, reviewed
or supported by the original author (kitsumed). Please do not report problems with this fork to the
original project; use this repository's issues instead.

If you just want the app, use the official ShizuCallRecorder from its
[releases](https://github.com/kitsumed/ShizuCallRecorder/releases), F-Droid or IzzyOnDroid.
If it helps you, please support the original author through the project's sponsor page.

## What this fork changes

All changes are kept as small patches in [`kb/patches`](kb/patches) and applied on top of upstream `main`:

| Patch | Change | Why |
|---|---|---|
| 0001 | App name **KB Call Recorder**, application ID **`com.kodbuzz.callrecorder`**, an original launcher icon | Required by the upstream license's Section 7 terms (no original name, ID or branding) |
| 0002 | "Unofficial FORK" notice with attribution and a link to the original project on the first-run screen and in Settings > About; "Report on GitHub" opens this fork's issues | Required by the Section 7 terms; keeps fork bug reports away from upstream |
| 0003 | Log tags match the code package instead of the application ID | The application ID differs from the Kotlin package in the fork |
| 0004 | Fork notice at the top of the README | Make the fork status clear |
| 0005 | Release lint check `ExtraTranslation` turned off | Upstream `main` has leftover translations of a removed string that fail the release build; temporary |
| 0006 | The welcome title, the "will not work on this device" message and the sponsor usage counter and notification title say KB Call Recorder (all languages) | The fork must not present itself under the original name; texts about the original project (the author's own story, sharing the original project, license link) are kept |

Apart from these, there are no functional changes to recording, no network access and no donation prompts of the fork's own.
The Kotlin/Java package names (`com.kitsumed.shizucallrecorder`) and all copyright and license notices are kept as they are.
The patches were prepared with the help of an AI coding assistant (Claude) and are deliberately limited to the items above. Following the original project's contributing guidelines, such commits carry an `Assisted-by: Claude` trailer instead of `Co-authored-by`.

Because the application ID is different, the fork installs next to the official app. Its settings,
permissions and Shizuku authorization are separate from the official app's.

## How it is built

[`.github/workflows/kb-sync-build.yml`](.github/workflows/kb-sync-build.yml) runs once a day (and on manual dispatch):

1. **Sync** ([`kb/sync.sh`](kb/sync.sh)): if upstream `main` moved, `main` here is rebuilt as upstream's tree
   plus the patches, and pushed as one commit. [`kb/UPSTREAM_COMMIT`](kb/UPSTREAM_COMMIT) records the upstream commit.
   Upstream's own workflows (docs deployment, issue bot, CodeQL) are left out of this fork.
   If a patch no longer applies, an issue is opened and nothing is released.
2. **Build**: signed release APK (R8 on, as upstream), checked for package name and version,
   with a [build provenance attestation](https://docs.github.com/en/actions/security-guides/using-artifact-attestations-to-establish-provenance-for-builds),
   published as a GitHub release, but only when upstream `main` changed since the last release (changes to the fork's patches alone wait for the next upstream change). versionName is `<upstream version>-kb.<build number>`, and the tag is the same string.

## License

GNU General Public License v3 or later, with the original project's additional terms under Section 7,
exactly as in [LICENSE](LICENSE). Original work Copyright (C) 2026-present kitsumed (Med).
