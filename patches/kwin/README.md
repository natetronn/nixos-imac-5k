# KWin patches

For KWin 6.8, used by [`modules/display.nix`](../../modules/display.nix).

| Patch | From |
|---|---|
| 0001, tile information for outputs | Xaver Hugl, [efd4f074](https://invent.kde.org/plasma/kwin/-/commit/efd4f0745633ad04db3fc5fd6fcaf50322917d88) |
| 0002, a rendering test | Xaver Hugl, [9a1b6ddd](https://invent.kde.org/plasma/kwin/-/commit/9a1b6ddd49359dd7a48a7c7a5bcee085e7fe824f) |
| 0003, tiled display support | Xaver Hugl, [2d0b2461](https://invent.kde.org/plasma/kwin/-/commit/2d0b24615d7baeaec68b920bca1df6839ae70c26) |
| 0004, keep the screen joined while its right half is gone | this repo, not sent to KDE |

The first three come from KWin [merge request 1174](https://invent.kde.org/plasma/kwin/-/merge_requests/1174), moved to
KWin 6.8. The merge request has changed since they were taken.

License: each patch is under the license of the KWin files it changes, named at the top of each file in
[KWin's source](https://invent.kde.org/plasma/kwin) (mostly GPL-2.0-or-later).
