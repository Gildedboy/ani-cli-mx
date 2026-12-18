# Random episode selection and autoplay — 2026-10-10

Implemented in the CLI workspace and `/home/gilded/ani-app` (phone and TV).
These are source changes; this task does not publish releases or new APKs.

## Behavior

- Episode selection offers `Elegir un capítulo aleatorio`, a one-shot choice.
  Selecting it does not change the automatic playback mode.
- CLI playback offers activate/deactivate random mode. Phone and TV players
  offer Manual, Continuo and Aleatorio controls. Continuous ordered advancement
  and random advancement are mutually exclusive.
- Random autoplay selects another catalog episode on completion, using the
  current managed mpv process or Android MediaController. Previous/Next remain
  in catalog order. Only immediate repeats are excluded, not every episode
  already watched during the session.
- With only the current episode available, autoplay stops. Movies omit random
  controls; offline Android playback never advances automatically.
- JKAnime selects a random catalog page without fetching the entire series.
  A singleton page containing only the current episode triggers one additional
  page lookup. Every page is reachable, but unequal page sizes mean unequal
  episode probabilities. Failed page lookups do not select an invented episode.
- Phone and TV share settings, selection policy and ViewModel logic. TV has
  dedicated controls for the remote. Android mode settings are persisted and
  older continuous settings remain readable. Cast autoplay is outside the
  Media3 completion flow; phone mode controls are hidden while casting.

## Validation

- CLI `./tests/sanity.sh --syntax`: passed, including local regression tests.
- New `tests/random-continuous.sh`: EOF random advancement, stale completion
  events, ordered manual Next, mode switching, single-episode catalogs, failed
  catalog requests and movie controls passed.
- Real mpv with local half-second audio fixtures: completion advanced
  `2 -> 1 -> 2 -> 1` in one process. No provider/network assumptions were needed.
- Android `:app:compileDebugKotlin` and `:tv:compileDebugKotlin`: passed.
  TV initially failed because the shared download notification referenced the
  phone activity; it now obtains the package's phone or Leanback launch intent.
- `EpisodeSelectionTest` and `PlaybackModeTest`: 9 tests passed in each module.
  Coverage includes decimals, season tokens, distant pages, failed pages,
  singleton pages, mode exclusivity, serialization compatibility and movie/
  offline completion policy.
- `JkAnimePaginationTest`: 2 focused tests passed in each module. An earlier
  broader app test run reported an unexpected request count (7 rather than 4);
  the isolated runs passed without changing the provider or its tests. The
  broader run is not reported as passing.
- `git diff --check`: passed in both workspaces.

No Android device was connected. Native Media3 completion, phone layout and TV
D-pad focus/activation remain pending on hardware or an emulator. Desktop mpv
validation does not validate Android playback. Existing unrelated modifications
in the Android workspace were preserved.
