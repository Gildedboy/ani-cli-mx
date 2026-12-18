# Doramasia and explicit SUB — 2026-10-13

Doramasia is available as a separate dorama provider in the CLI, phone and TV.
The public SeriesAPI GraphQL endpoint supports search, seasonal episode
pagination and episode links without login. Incomplete page batches fail
instead of returning a partial episode catalogue. Provider IDs remain separate
from PelisPlusHD and anime references.

Validated title: **Belleza verdadera / True Beauty**, season 1 episode 1.
Search found `true-beauty`; the episode catalogue contained all 16 published
episodes. Doramasia identified original Korean audio with Spanish HARDSUB.
The VOE mirror resolved to HLS, and the CLI's debug run selected `SUB` with its
final embed referrer. mpv decoded 1280x720 video. A frame at 120 seconds showed
Spanish text: “¿Qué es eso?”. This confirms subtitles in the actual video,
not just a catalogue label.

The Android provider's live JVM check passed search, episodes, SUB resolution,
referrer preservation and retrieval of a real media segment. Phone and TV
provider tests passed: 24 executed and one live check skipped per module in
the local run. The live check ran separately and passed. Release builds and
lint passed for both modules with zero lint errors. The CLI local regression
suite and the new catalogue/language checks passed.

PelisPlusHD's same episode exposes only LAT in Embed69. Explicit SUB therefore
fails instead of being mislabeled. Both implementations now recognize direct
language selectors; SUB can use Streamwish or Vidhide in direct/encrypted
entries. Explicit language choices never fall back to dubbed audio.

Phone alpha41 (versionCode 41) and TV alpha10 (versionCode 10) use the existing
signing certificate. APKs, installation notes and checksums were exported to
`/home/gilded/ani-app/release` and
`C:\Users\Gilded\Documents\ani-cli-mx-android-builds` in versioned subfolders.

- Phone SHA-256: `3efc537bdcd7ab683ba97d8c1aefa20f39d2508d0e92156d02d13aa1e18c3c5d`
- TV SHA-256: `ecd3adf75f68de38a3a86046474663ea9ffb5c237c56f6b0d93940321943ead8`

No phone or TV was attached. Android Media3 playback and physical D-pad
navigation remain pending; JVM/desktop checks do not replace those checks.
