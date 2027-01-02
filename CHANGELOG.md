# Changelog

## 2027.01.02

### Publishing takes a lock

**What Changed.** Packages are now built side by side, so `up.sh` waits until no package is being copied in and no other publish is running.

**Technical Details.** `lock_repo()` takes `~/.cache/kiro-build/repo-<name>.lock` alone; the builds take the same lock shared while they copy.

**Files Modified.** `up.sh`

### chaotic.sh uses the official geo-mirror of Chaotic-AUR

**What Changed.** `chaotic.sh` gets `chaotic-keyring` and `chaotic-mirrorlist` through `geo-mirror.chaotic.cx`, the address Chaotic-AUR asks everyone to use, instead of one fixed server. Reported by Technetium1 on GitHub.

**Technical Details.** geo-mirror answers with a redirect to the closest up-to-date mirror, so both `curl` calls follow redirects (`-L`). They also stop on a server error (`-f`), so an error page is never saved as a package.

**Files Modified.** `chaotic.sh`

## 2026.12.31

### New look for the website

**What Changed.** The page of the repo has the look of the Kiro website: dark and light, twelve accent colours, larger pictures and shorter text. The package names on it are today's: the `edu-*` names are gone, and Arc shows its 57 colours again instead of 0.

**Technical Details.** `index.html`, `css/`, `dist/` and `assets/js/` are generated; the source is kept outside this repo. `repo.sh` counts `kiro-arc-*` for the number of Arc colours, the old name `arcolinux-arc-*` no longer exists.

**Files Modified.** `index.html`, `css/style.css`, `dist/tailwind.css`, `assets/`, `repo.sh`

## 2026.12.28

### Four -nemesis packages back for one test, then out again

**What Changed.** `kiro-bootloader-grub-nemesis`, `plymouth-theme-kiro-logo-nemesis`, `kiro-hwd-nemesis` and
`kiro-iso-builder-nemesis` were in the repo for the evening: a Kiro-next ISO can't be built without them. The test is
done, so they are out again.

**Technical Details.** Package and signature deleted, database rebuilt by `repo.sh`. The next Kiro-next ISO needs them
again: build the four first, remove them after.

**Files Modified.** `x86_64/`, `index.html` (package count)

## 2026.12.26

### kirotux-wallpapers now comes from this repo

**What Changed.** `kirotux-wallpapers` (22 free Kiro Atelier paintings) moved here from kirotux_repo. Kiro installs without
kirotux_repo could not resolve it as a dependency; every Kiro install has nemesis_repo.

**Technical Details.** The same signed 26.11-01 package, not rebuilt, so nobody downloads it again. The seasonal
wallpaper packages stay in kirotux_repo: all ten would push this repo over the 1 GB limit of GitHub Pages.

**Files Modified.** `x86_64/`, `CHANGELOG.md`

## 2026.12.25

### kiro-hlwm-nemesis removed

**What Changed.** The test package `kiro-hlwm-nemesis` is out of the repo; `kiro-hlwm` stays.

**Technical Details.** Package and signature deleted, database rebuilt by `repo.sh`.

**Files Modified.** `x86_64/`

## 2026.12.23

### volctl-kiro and snixembed-kiro removed

**What Changed.** Both packages are out of the repo: every Kiro X11 tiling WM now uses pasystray (Arch extra) as volume icon.

**Files Modified.** `x86_64/`

## 2026.12.19

### up.sh keeps the repo at one commit

**What Changed.** Every publish now replaces the history with one snapshot commit of the current tree, force-pushes it and garbage-collects `.git`. Package binaries no longer pile up in the history (3.4G `.git`), so `cleanup.sh` is no longer needed by hand. No `git pull` at the start: this machine is the only writer.

**Technical Details.** Same change as kiro_repo's up.sh (tested there first): `checkout --orphan __snapshot` + commit + `branch -M` + `push --force -u`, then `reflog expire --expire=now --all` and `gc --prune=now`; a clean tree that is already the one commit on origin is skipped. The chaotic.sh / cachyos.sh / repo.sh steps are unchanged.

**Files Modified.** `up.sh`

### up.sh: normal commits on weekdays, squash to one commit once per Saturday

**What Changed.** A publish took about 3 minutes, 124s of it the push: the orphan snapshot commit has no parent, so git uploaded the whole 737M tree on every run. Now a weekday publish is a normal commit + push that sends only the changed packages. Once per Saturday up.sh squashes the history to one commit, force-pushes it and runs the gc, so the full upload happens once a week. GitHub holds at most a week of commits.

**Technical Details.** `git_commit_and_push`: commit if the tree is dirty; then squash when `date +%u` is 6 and the root commit (`log --max-parents=0 --format=%cs`) is not dated today (so a second Saturday run commits normally); else plain `push -u` when HEAD differs from `origin/<branch>`; else "Nothing to publish". Tested in a sandbox clone with a local bare remote and a faked `date`: weekday changes add commits, a no-change run is a no-op, the first Saturday run squashes to 1, the next Saturday run commits normally.

**Files Modified.** `up.sh`

### up.sh: git gc only on Saturdays, no delta compression for packages

**What Changed.** The full `git gc --prune=now` after each publish now runs only on Saturdays. Replaced package files now stay in the local `.git` for at most a week. Measured afterwards: the gc takes only 2–20s. The slow part is the push (124 of 178s): an orphan commit has no parent, so git uploads all 737M again on every publish.

**Technical Details.** The reflog expire + gc block is wrapped in `[[ "$(date +%u)" -eq 6 ]]`. A new `.gitattributes` marks `*.zst` and `*.sig` as `-delta`: they are already compressed, so git's delta search during gc and push only cost time.

**Files Modified.** `up.sh`, `.gitattributes` (new)

### All -nemesis packages removed

**What Changed.** The 30 `-nemesis` test twins (archlinux-tweak-tool-nemesis, kiro-*-nemesis, ohmychadwm-nemesis, plymouth-theme-kiro-logo-nemesis) are out of the repo. They are only built when a twin is being tested; its flow puts it back then.

**Technical Details.** `repo-remove` on a `.tar.gz` copy of `nemesis_repo.db` (repo.sh only adds, so deleting the files alone would leave the entries), then `git rm` of the 60 package and signature files and `up.sh`. No other package depends on a twin.

**Files Modified.** `x86_64/nemesis_repo.db`, `x86_64/nemesis_repo.files`, `x86_64/*-nemesis-*` (deleted), `index.html` (package count)

## 2026.12.11

### cleanup.sh deletes tags too

**What Changed.** `cleanup.sh` now deletes every tag, locally and on origin, before the gc. A tag left in place keeps the whole old history alive, as one did on kiro_repo (1.4G kept).

**Technical Details.** New `delete_tags` step between `force_push` and `gc_local`, copied from the canonical Kiro-HQ `cleanup.sh`.

**Files Modified.** `cleanup.sh`

## 2026.12.06

### kiro-hyprland, kiro-hyprland-nemesis and kiro-ohmyniri retired

**What Changed.** The plain Hyprland edition, its test twin and the Ohmyniri edition leave nemesis_repo. ATT stopped offering them on 2026-11-30 and no ISO or other package depends on them; the Hyprland DMS/Noctalia/Impasto/Caelestia and Niri DMS/Noctalia editions stay. Systems that have one installed keep it, but it gets no further updates.

**Technical Details.** Packages and signatures removed from `x86_64/`; `repo.sh` regenerated the database (507 → 504 packages) and the counts on `index.html`. The build recipes, flow scripts and source repos are retired the same day.

**Files Modified.** `x86_64/` (3 packages + `.sig` removed, `nemesis_repo.db`, `nemesis_repo.files`), `index.html`

## 2026.11.27

### blueberry and gnome-bluetooth moved to chaotic-aur

**What Changed.** chaotic-aur accepted our request (#4638) and now builds blueberry and its legacy gnome-bluetooth 3.34 dependency, so both leave nemesis_repo. chaotic-aur ships the same versions (1.4.8-2 and 3.34.5+r16+g61cfff1c-3), so installed systems keep working and future updates come from there. The Utilities card on `index.html` no longer lists blueberry or ckb-next (ckb-next-git left for chaotic-aur on 2026-11-18).

**Technical Details.** Packages and signatures removed from `x86_64/`; `repo.sh` regenerated the database (482 → 480 packages) and the counts on `index.html`. ATT and the kiro-iso package lists ask for blueberry by name, and both ISOs enable chaotic-aur, so they now get it from there.

**Files Modified.** `x86_64/` (2 packages + `.sig` removed, `nemesis_repo.db`, `nemesis_repo.files`), `index.html`

## 2026.11.20

### python-pywal16 moved to chaotic-aur

**What Changed.** chaotic-aur builds python-pywal16, so it leaves nemesis_repo. chaotic-aur ships the same version (1:3.8.15-1), so installed systems keep working and future updates come from there. Checked on the v26.11.20 Kiro ISO first: with both repos enabled, nemesis_repo won because it is listed first, so chaotic-aur's copy never reached users.

**Technical Details.** Package and signature removed from `x86_64/`; `repo.sh` regenerated the database (482 → 481 packages) and the counts on `index.html`. chaotic-aur's build lacks the Kiro `replaces=('python-pywal')` delta, so a system still on the old python-pywal is no longer swapped to pywal16 on -Syu.

**Files Modified.** `x86_64/` (package + `.sig` removed, `nemesis_repo.db`, `nemesis_repo.files`), `index.html`

## 2026.11.18

### xautolock moved to chaotic-aur

**What Changed.** chaotic-aur accepted our request (#4623) and now builds xautolock, so it leaves nemesis_repo. chaotic-aur ships the same version (2.2-8), so installed systems keep working and future updates come from there.

**Technical Details.** Package and signature removed from `x86_64/`; `repo.sh` regenerated the database (483 → 482 packages) and the counts on `index.html`.

**Files Modified.** `x86_64/` (package + `.sig` removed, `nemesis_repo.db`, `nemesis_repo.files`), `index.html`

### pacman-hook-kernel-install moved to chaotic-aur

**What Changed.** chaotic-aur accepted our request (#4626) and now builds pacman-hook-kernel-install, so it leaves nemesis_repo. chaotic-aur ships the same version (0.16.0-1), so installed systems keep working and future updates come from there.

**Technical Details.** Package and signature removed from `x86_64/`; `repo.sh` regenerated the database (484 → 483 packages) and the counts on `index.html`. The "Chaotic mirror bits" card no longer lists it.

**Files Modified.** `x86_64/` (package + `.sig` removed, `nemesis_repo.db`, `nemesis_repo.files`), `index.html`

### ckb-next-git and dracula-colors-xfce4-terminal moved to chaotic-aur

**What Changed.** chaotic-aur accepted our requests (#4597, #4625) and now builds ckb-next-git and dracula-colors-xfce4-terminal, so they leave nemesis_repo. chaotic-aur ships the same versions (1:0.6.2.r164.ge22eaf2f-1 and 1.2-2), so installed systems keep working and future updates come from there.

**Technical Details.** Packages and signatures removed from `x86_64/`; `repo.sh` regenerated the database (486 → 484 packages) and the counts on `index.html`.

**Files Modified.** `x86_64/` (2 packages + `.sig` removed, `nemesis_repo.db`, `nemesis_repo.files`), `index.html`

### Seven packages moved to chaotic-aur

**What Changed.** chaotic-aur accepted our requests and now builds caelestia-cli, cpuid, sysz, ttf-material-design-iconic-font, ttf-rubik-vf, volctl and wvkbd, so they leave nemesis_repo. Installed systems keep working: chaotic-aur ships the same versions, newer for wvkbd (0.21-1) and volctl (1.0.1-1), and future updates come from there.

**Technical Details.** Packages and signatures removed from `x86_64/`; `repo.sh` regenerated the database (493 → 486 packages) and the counts on `index.html`.

**Files Modified.** `x86_64/` (7 packages + `.sig` removed, `nemesis_repo.db`, `nemesis_repo.files`), `index.html`

## 2026.11.17

### sway-scroll moved to chaotic-aur, wlroots0.18 dropped

**What Changed.** sway-scroll (the compositor of the Kiro scroll edition) is now built by chaotic-aur, so it leaves nemesis_repo. Installed systems keep working: chaotic-aur ships the same version (1.12.21-1) and future updates come from there. wlroots0.18 goes too: sway-scroll was the only package that used it; chaotic-aur's sway-scroll brings its own wlroots.

**Technical Details.** The package and its signature are removed from `x86_64/`; the next `up.sh` run regenerates the database without it.

**Files Modified.** `x86_64/sway-scroll-1.12.21-1-x86_64.pkg.tar.zst`, `x86_64/wlroots0.18-0.18.3-1-x86_64.pkg.tar.zst` (+ `.sig`, removed), `x86_64/nemesis_repo.db`, `x86_64/nemesis_repo.files`, `index.html` (package count)

## 2026.10.01

### archlinux-logout-gtk4 is now archlinux-logout

**What Changed.** The logout app's package and repo names carried a GTK version suffix that says nothing to users. Everything it installs was already named `archlinux-logout`, so only the package name and the references to it change.

**Technical Details.** The landing page lists the app under its new name. The old `archlinux-logout-gtk4-26.09-04` package file and its signature were removed from `x86_64/` once the new package was published. The frozen KIROTUX ISOs that still list `archlinux-logout-gtk4` now resolve that name through the new package's `provides=(archlinux-logout-gtk4)`.

**Files Modified.**
- `index.html`
- `x86_64/archlinux-logout-gtk4-26.09-04-any.pkg.tar.zst(.sig)` (removed)

## 2026.09.18

### What Changed
- **Dropped the dead `kiro-waylands` meta-package from the repo.** It was a
  July build (`26.07-01`) describing itself as a shell-config meta-package
  (bash/zsh/fish), with no build recipe left anywhere in the build trees and no
  package in the repo depending on it. It was the only repo package that was
  both unbuildable and unreferenced, so it could never be refreshed — only
  served stale. Package count 485 -> 484.

- **Rolled `volctl` back from `1.0.0-2` to `0.9.5-1`.** The 1.0.0 build added
  earlier the same day is upstream's Rust/GTK4 rewrite, which is SNI-only: it
  dropped the GtkStatusIcon/XEmbed tray the Python 0.9.x used and now requires
  an `org.kde.StatusNotifierWatcher` owner on the session bus. chadwm, dusk and
  qtile implement only the legacy XEmbed systray, so on every X11 edition volctl
  failed to register, showed a GTK error dialog and exited — a silent loss of
  the volume tray for anyone who updated. Four autostarts call `run volctl`
  (ohmychadwm, kiro-chadwm, kiro-dusk, kiro-qtile) and the ISO ships the
  package, so the regression covered all X11 editions at once. The Wayland
  KIROTUX editions keep `volctl` commented out and were unaffected.

### Technical Details
- Removed the package and its detached signature, then re-ran `repo.sh` rather
  than calling `repo-remove`. `repo.sh` deletes `nemesis_repo*` and rebuilds the
  db from the full package glob, so a manual `repo-remove` would be undone on
  the next run; it also needs a `.db.tar.gz` name, while the published db is a
  bare `nemesis_repo.db`.
- Before deleting, the db was extracted and grepped unanchored for
  `kiro-waylands` so that a versioned `%DEPENDS%` (`kiro-waylands>=26.07`) or an
  `%OPTDEPENDS%` (`name: reason`) could not hide from an anchored match. The
  only hits were the three inside its own `desc` entry (`%NAME%`, `%BASE%`,
  `%PROVIDES%`) plus its `%FILENAME%`.
- All signatures were current before the run, so the signing loop in `repo.sh`
  was a no-op and no gpg passphrase prompt was hit.
- Verified after the rebuild: 484 package files, 484 db entries, no
  `kiro-waylands` in the db, zero orphaned `.sig` files. The 484/484 match
  matters because `repo-add -R` prunes superseded package files from disk — a
  lower count would have meant it pruned something unintended.
- `index.html` counts are regenerated by `repo.sh` from the freshly built db, so
  the website badge and the "What's inside" paragraph moved 485 -> 484 on their
  own.

- No rebuild was needed: the previously published `volctl-0.9.5-1-any.pkg.tar.zst`
  was still in the local pacman cache together with its detached signature, and
  `gpg --verify` confirmed it as a good signature from the Kiro signing subkey
  `33B761B0EE5AD4FD` — the same subkey `repo.sh` signs with. The signed pair was
  copied straight back into `x86_64/`.
- The restored `.sig` was `touch`ed so it is strictly newer than its package.
  `repo.sh` re-signs whenever `pkg -nt pkg.sig`, and a re-sign would have blocked
  on an interactive gpg passphrase prompt mid-run.
- Reverted via `repo.sh` rather than `repo-add`/`repo-remove`, for the reason
  recorded under the `kiro-waylands` removal above: `repo.sh` rebuilds the db
  from the full package glob, so manual db surgery is undone on the next run.
- Deliberately a plain revert, not an `epoch=1` forced downgrade. `1.0.0-2` beats
  `0.9.5-1` in pacman's version comparison, so this protects everyone who had not
  yet updated — the bad build was only live for roughly two hours — while anyone
  who did update stays on 1.0.0-2 until they run `pacman -Syuu`. An epoch would
  have pulled those users back automatically but is permanent metadata that every
  future 1.0.x adoption would have to carry forward.
- `xapp-sn-watcher` was ruled out as a no-new-dependency shim: it is already
  present via `xapp`, but testing it on the bus showed it claims only
  `org.x.StatusNotifierWatcher`, never the `org.kde.` name volctl looks up.
- Package count stays 484 and `index.html` was regenerated unchanged: one package
  file replaced another, `any` in place of `x86_64`.

### Files Modified
- x86_64/kiro-waylands-26.07-01-any.pkg.tar.zst (deleted)
- x86_64/kiro-waylands-26.07-01-any.pkg.tar.zst.sig (deleted)
- x86_64/nemesis_repo.db (rebuilt)
- x86_64/nemesis_repo.files (rebuilt)
- index.html (package counts)
- x86_64/volctl-1.0.0-2-x86_64.pkg.tar.zst (deleted)
- x86_64/volctl-1.0.0-2-x86_64.pkg.tar.zst.sig (deleted)
- x86_64/volctl-0.9.5-1-any.pkg.tar.zst (restored)
- x86_64/volctl-0.9.5-1-any.pkg.tar.zst.sig (restored)

## 2026.08.25

### What Changed
- **Fixed `cachyos.sh` — it had silently stopped checking for new upstream
  versions.** The three tracked packages were written as one quoted string, so
  the loop ran once against a package literally named
  `"mangowm scx-manager scenefx0.5"` and always printed *"No remote version
  found"*. Nothing had been mirrored from cachyos since the extra packages were
  added. With the fix, two pending updates were picked up immediately:
  `mangowm 0.15.0-1 → 0.16.0-1` and `scx-manager 1.15.11-1 → 1.15.12-1`.

### Technical Details
- `cachyos.sh`: `PACKAGES=("mangowm scx-manager scenefx0.5")` →
  `PACKAGES=("mangowm" "scx-manager" "scenefx0.5")`. A bash array literal splits
  on the quoting, not on whitespace inside a quoted element — one pair of quotes
  around the whole list yields a single element.
- `cachyos.sh`: download hardened to `curl -fL --retry 2`. Without `-f`, a 404
  or mirror hiccup writes the HTML error body to disk under the package
  filename, and that bogus file then gets signed and published by `repo.sh`.
  Also dropped the double slash in the URL (`$URL` already ends in `/`).
- No `.sig` fetch or `repo-add` was added here on purpose: `repo.sh` (which
  `up.sh` runs right after `cachyos.sh`) already signs any package missing a
  `.sig` with the Kiro key and rebuilds the db, and `repo-add -R` prunes the
  superseded `0.15.0` / `1.15.11` files plus their orphaned `.sig`s.

### Files Modified
- cachyos.sh
- x86_64/mangowm-0.16.0-1-x86_64.pkg.tar.zst (fetched)
- x86_64/scx-manager-1.15.12-1-x86_64.pkg.tar.zst (fetched)

## 2026.07.05

### What Changed
- **Started mirroring `mangowm` from the cachyos repo into nemesis_repo** so the
  Kiro mango edition (`kiro-mango`) can pull its compositor from our own repo.
  Version tracked matches cachyos exactly: `0.14.4-1`.

### Technical Details
- `cachyos.sh`: set `PACKAGES=("mangowm")` (was empty). The script diffs the
  cachyos mirror against the local copy and downloads only when the version
  differs, so `up.sh` keeps mangowm in lockstep with cachyos going forward.
- `up.sh`: re-enabled the `cachyos.sh` block in `main()` (was commented out while
  `PACKAGES` was empty) so the mirror step runs as part of the normal flow.
- The `.pkg.tar.zst` is fetched from cachyos, but the `.sig` is **not** — packages
  are re-signed with the Kiro key (`33B761B0EE5AD4FD`) by `repo.sh`, which also
  adds mangowm to the db. Signing needs an interactive passphrase, so the Kiro
  `.sig` is produced when Erik runs `up.sh`/`repo.sh` on the box.

### Files Modified
- cachyos.sh
- up.sh
- x86_64/mangowm-0.14.4-1-x86_64.pkg.tar.zst (fetched)

## 2026.06.17

### What Changed
- **Removed 28 legacy `edu-*` packages now superseded by their `kiro-*`
  equivalents.** Every `edu-X-git` package whose `kiro-X` replacement is already
  built in the repo was deleted (56 files: each `.pkg.tar.zst` + its `.sig`), and
  the db rebuilt. The only EDU holdout kept is `edu-sddm-simplicity-qt6-git`,
  because no `kiro-sddm-simplicity-qt6` exists yet — remove it once that variant
  ships.

### Technical Details
- Match rule: `edu-X-git` → `kiro-X` (drop the `edu-` prefix and `-git` suffix);
  `edu-arc-kde` had no `-git` suffix. 28 of 29 EDU packages had a Kiro match.
- Removed packages: edu-arc-dawn-git, edu-arc-kde, edu-awesome-git,
  edu-bspwm-git, edu-chadwm-git, edu-dot-files-git, edu-i3-git, edu-leftwm-git,
  edu-neo-candy-arc-git, edu-neo-candy-arc-mint-grey-git,
  edu-neo-candy-arc-mint-red-git, edu-neo-candy-qogir-git,
  edu-neo-candy-tela-git, edu-papirus-dark-tela-git,
  edu-papirus-dark-tela-grey-git, edu-plasma-keybindings-git,
  edu-plasma-servicemenus-git, edu-polybar-git, edu-powermenu-git,
  edu-qtile-git, edu-rofi-themes-git, edu-sddm-simplicity-git, edu-shells-git,
  edu-surfn-numixs-blue-git, edu-system-files-git, edu-variety-config-git,
  edu-vimix-dark-tela-git, edu-xfce-git.
- After `repo.sh` rebuild the db holds exactly one `edu-*` entry
  (`edu-sddm-simplicity-qt6-git`); index.html counts auto-refreshed to 218
  packages, 56 arc variants.

### Files Modified
- `x86_64/` — 56 package/signature files deleted; `nemesis_repo.db` /
  `nemesis_repo.files` rebuilt
- `index.html` — package counts regenerated by `repo.sh`

## 2026.06.14

### What Changed
- Fixed `repo.sh` so **epoch-versioned packages can't be clobbered by an older
  build**. `kiro-keyring` gained `epoch=1` (to overtake a stray `20260613-1`
  build installed across the fleet), producing `kiro-keyring-1:26.06-16`. On
  publish, `repo-add` mis-ranked it: the stale `26.06-14` file was processed last
  and overwrote the newer entry, deleting the epoch package from disk. Root cause
  was `pacsort` being called without `-f`.
- **Corrected `index.html` against the live repo and auto-generated its counts.**
  The landing page claimed "146 packages" (×2) and "57 variants" — the live db
  actually holds 248 packages and 56 `arcolinux-arc-*` theme variants. Both
  numbers are now derived from the freshly-built db in `repo.sh` and injected into
  `index.html` on every publish, so they can never drift again. Also replaced the
  install section's raw `Server = …` stanza with the canonical `kiro-keyring` +
  `kiro-mirrorlist` / `Include = /etc/pacman.d/kiro-mirrorlist` flow, matching the
  README and the shipped `/etc/pacman.conf`.

### Technical Details
- `repo.sh` now feeds `repo-add` via `pacsort -f` (files mode) instead of bare
  `pacsort`. Without `-f`, pacsort sorts the raw lines and ranks `1:26.06-16`
  *before* `26.06-14` (the `1:` lexically precedes `2`), so the older build was
  processed last and won; `repo-add -R` then pruned the newer package file. With
  `-f`, pacsort parses the full `name-epoch:ver-rel-arch.pkg.tar.zst` filename and
  orders by true version, so the newest build is always processed last and wins.
- Epoch is permanent on `kiro-keyring` from here on — never remove it.
- `README.md`: reworked the "Add the repository" section to match the
  arcolinux-nemesis website/README — helper one-liner as the lead path, canonical
  `[nemesis_repo]` / `Include = /etc/pacman.d/kiro-mirrorlist` block (shipped by
  `kiro-mirrorlist`), and a by-hand bootstrap (temporary `Server =` → trust key →
  install `kiro-keyring` + `kiro-mirrorlist`). Dropped the duplicate helper
  one-liner from the Signing key section and the old `SigLevel = Optional` advice.

### Files Modified
- `repo.sh`
- `README.md`
- `index.html`
- `CHANGELOG.md`

## 2026.06.13

### What Changed
- `repo.sh` now **PGP-signs every package** before building the database — the
  repo-build step of Phase A signing for `nemesis_repo`. Closes the gap where the
  whole fleet pulled binaries from GitHub Pages with no cryptographic proof of who
  built them. SigLevel on the client stays `Never` for now (sigs present but
  ignored → no risk to existing installs); the `Optional → Required` flips come
  once `kiro-keyring` is deployed across the fleet.
- Published the **Kiro Signing Key** (`149ABD0C3A0563EE`) to two public keyservers
  — `keyserver.ubuntu.com` and `keys.openpgp.org` (email-verified UID) — so anyone
  can fetch and verify it. Documented the fingerprint + keyserver import commands
  in the README under a new **Signing key** section.

### Technical Details
- Detach-sign loop before `repo-add`, scoped to the Kiro signing subkey
  (`gpg --detach-sign -u 33B761B0EE5AD4FD`); signs only when the `.sig` is missing
  or older than the package, so re-runs don't re-sign the whole repo (avoids git
  churn). Fail-loud: a signing error aborts the run rather than publish a
  half-signed repo.
- **Packages-only** signing — `repo-add` stays without `-s` (db unsigned), so the
  client uses `SigLevel = Required DatabaseOptional` later and the
  `.db.tar.gz → .db` rename is untouched.
- Orphan-sig cleanup after `repo-add -R` prunes superseded packages, so no `.sig`
  is served without its package.
- First run: 246/246 packages signed, 0 missing, 0 orphans; db built clean. Key:
  master `149ABD0C3A0563EE [C]` (offline) + signing subkey `33B761B0EE5AD4FD [S]`,
  UID `Kiro Signing Key`. Not pushed from here — Erik's build flow runs `repo.sh`
  + `up.sh` to publish.

### Files Modified
- `repo.sh`
- `README.md`

## 2026.06.03

### Rolled back the broken plymouth-theme-kiro-logo package
- Reverted the served `plymouth-theme-kiro-logo` package `26.06-02 → 26.06-01`
  via `git revert` (new revert commit, no force-push). The `-02` build broke the
  boot splash (logo dropped out, prompt fell back to text), so the repo serves
  `-01` again. GitHub Pages confirmed serving `-01`; `-02` returns 404.
- Note: pacman won't auto-downgrade; boxes already on `-02` need
  `pacman -S nemesis_repo/plymouth-theme-kiro-logo` to return to `-01`.
- The reverted theme source and the card/wedge rework live in the separate
  `plymouth-theme-kiro-logo` and `plymouth-theme-kiro-logo-nemesis` repos.

## 2026.05.29

### Adopted the canonical shared web design system
- `css/style.css` is now synced byte-identical from the canonical
  `Kiro-HQ/web-shared/style.css` via the new HQ `propagate-web-shared.sh` — no
  longer hand-edited here (header now points to the canonical source).
- Wrapped the footer in `<!-- KIRO:FOOTER START -->` / `<!-- KIRO:FOOTER END -->`
  markers so the sync script can manage it, and **de-duplicated** it: removed the
  second "Part of the Kiro project" link that pointed to the same
  `https://kiroproject.be` URL as the existing `kiroproject.be` link.
- Files: `index.html`, `css/style.css`.

## 2026.05.24

### Shared-asset propagation + Patreon + wrap fixes (later session)
- Synced the canonical web assets via the new HQ `propagate-assets.sh`: added
  `assets/branding/youtube-banner.png` (the repo already used
  `assets/screenshots/`).
- Added a **Patreon** support pill (https://www.patreon.com/c/kiroproject) with
  coral `.pill-patreon` styling to `index.html`.
- Added `white-space:nowrap` to `.pill` (Ko-fi label) and `.nav a` ("Add the
  repo") so labels and nav items no longer wrap to two lines.
- Left the `Server = https://erikdubois.github.io/$repo/$arch` line untouched —
  it's correct pacman config (the 404 is browser-only on the bare directory).

### What Changed
- Rewrote `README.md` to state the repo's identity: a pacman repo of extras you add **after** a clean install (Spotify and friends), not part of the base system.
- Added a plain-language note distinguishing nemesis_repo from `kiro_repo` (the install-time Calamares repo that disappears after reboot), so the sibling repos no longer read as interchangeable.
- Updated the walkthrough video to https://youtu.be/ocKZIzAb7GQ (was `guHmlOP0MQo`).
- Added a screenshots gallery to the README (six `.webp` desktop/tool shots in a table) and the same gallery to the Pages site (`index.html`) as a new `#gallery` section that the existing nav link already pointed at, with a `.shot-grid` / `.shot` block in `css/style.css` reusing the slate/accent tokens.
- Fixed the footer website link in `index.html` from `erikdubois.be` to `https://kiroproject.be`.

### Technical Details
- Kept all working content (pacman.conf snippet, `bit.ly/nemesis-repo` curl one-liner, websites, social links); grouped the two install methods under a new "Add the repository" heading.
- Deliberately avoided HQ-internal terms and EDU/KIRO tree paths since this is a public-facing README.
- Gallery markup/CSS mirror the kiro_repo site so the two sibling Pages stay consistent.

### Files Modified
- README.md (rewritten + screenshots gallery)
- index.html (gallery section + footer link → kiroproject.be)
- css/style.css (.shot-grid / .shot gallery styles)
- CHANGELOG.md (updated)

## 2026.05.23

### What Changed
- Added a proper GitHub Pages landing page (`index.html`) to replace the default Jekyll-rendered README at https://erikdubois.github.io/nemesis_repo/.
- Page now matches the kiro-website design: dark slate-950 surface, sky accent with the visitor-switchable 5-colour palette, shared Kiro branding/favicons, hero, copy-to-clipboard install steps, a package overview grid, and a YouTube walkthrough embed.

### Technical Details
- Self-contained design (no Tailwind build step) so the CSS can be committed and served straight from the Pages repo. Hand-written `css/style.css` reproduces the kiro design tokens with semantic class names; `dist/` build tooling deliberately avoided to keep a pacman package repo free of Node tooling.
- Accent switcher and copy-button JS mirror kiro-website (localStorage key `nemesis-accent`); palette tokens are CSS variables `--accent-200..500`.
- Added `.nojekyll` so `assets/` and the `x86_64/` package files are served verbatim. "Browse packages" links point at the GitHub file tree because Pages does not generate directory listings.
- Copied shared branding (`logo.png` + favicons) from kiro-website into `assets/branding/`.

### Files Modified
- index.html (created)
- css/style.css (created)
- .nojekyll (created)
- assets/branding/* (logo + favicons, copied from kiro-website)
- CHANGELOG.md (updated)

## 2026.05.21

### What Changed
- Initial markdown scaffold added per the ecosystem MD-scaffold rule ([HQ/CLAUDE.md](~/Insync/Kiro/Kiro-HQ/CLAUDE.md#required-markdown-scaffold-every-repo)).
- Stubs created for `CHANGELOG.md`, `CLAUDE.md`, `IDEAS.md`, `TODO.md` (whichever were missing).
- README rewritten with real install/usage content (replaced earlier one-line stub) where applicable.

### Files Modified
- CHANGELOG.md (created)
- CLAUDE.md (created where missing)
- IDEAS.md (created where missing)
- TODO.md (created where missing)
- README.md (rewritten where it was a stub)
