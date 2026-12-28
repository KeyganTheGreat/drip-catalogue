# Focus Block

A small, system-wide website blocker for Omarchy/Linux, written in
[Blood](https://blood-lang.org/). YouTube, X (Twitter) and every site you add
live in one **Block list**, each with its own on/off switch. Block from every
browser at once, optionally behind a timed focus session that needs your app
password to end early.

## What you need

- Blood 0.0.24 (`~/.blood/bin/blood`; installed with the official installer).
- Clang 23 with `lld`, and `~/.local/bin/wgpu-cc` pointing at Clang with
  wgpu-native v29 headers and libraries under `/usr/local`.
- Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig development
  libraries (already present on a standard Omarchy install).
- A terminal once, for `sudo`, to install the root helper.

## Install

From a terminal in this folder:

```bash
./scripts/install.sh
```

This builds both binaries and installs:

| What | Where |
| --- | --- |
| App | `~/.local/bin/focusblock` (also **Focus Block** in the app launcher) |
| Icon and launcher entry | `~/.local/share/icons/hicolor/scalable/apps/focusblock.svg`, `~/.local/share/applications/focusblock.desktop` |
| Root helper | `/usr/local/libexec/focusblock/helper` (root-owned, mode 0755) |
| Sudoers rule | `/etc/sudoers.d/focusblock` (mode 0440) |
| Helper state | `/var/lib/focusblock/` (root-owned, mode 0700) |
| Chromium policy | `/etc/chromium/policies/managed/focusblock.json` |
| Google Chrome policy | `/etc/opt/chrome/policies/managed/focusblock.json` |
| Omarchy bar widget | `~/.config/omarchy/plugins/shriar.focusblock/` (Focus Block lock indicator on the top bar) |
| Bar timer cache | `~/.local/state/focusblock/session.json` (display-only deadline) |

The sudoers rule lets only the installing user run only that exact helper, with
no arguments. The helper reads one JSON request from stdin and writes one JSON
response to stdout. It can only edit Focus Block's marked section of
`/etc/hosts`, the two Focus Block browser-policy files, and its own state.

For development:

```bash
./scripts/build.sh   # build/focusblock and build/focusblock-helper
./scripts/test.sh    # blood check + all tests (no root needed)
```

## Using Focus Block

### One block list, every site switchable

- The **Block list** contains **YouTube**, **X (Twitter)** and every website
  you add, all in one card. Every row has the same on/off switch.
- Clicking a row toggles that site on or off. Custom rows also have **Remove**
  (hidden while a focus session is locking the list).
- Use **Add a website** below the list: paste a full link or type a domain and
  press Enter or **Add site**. Focus Block strips the scheme, path, port and
  `www.`, converts international domains to punycode, and adds the site to the
  same block list, switched on. It blocks the domain and all of its subdomains
  in Chromium/Chrome, and `example.com` + `www.example.com` through hosts.
  Links, IP addresses, single-label names and invalid input are rejected.
- A custom site switched off stays on the list, greyed out, and can be switched
  back on at any time. Adding the same site again just reminds you it is already
  on the list.
- Drag any website — YouTube, X or any custom site — by its `≡` handle (or
  its row) up or down to arrange the whole block list. A floating copy follows
  the pointer smoothly while rows make room, and the final order is saved
  immediately, survives restarts and is allowed even while a focus session is
  locked. Existing saved state migrates with YouTube, X and the existing custom
  order preserved.
- The **Blocking switch in the header** is the master switch. Turning it off
  removes all blocking immediately while keeping your saved list and each
  site's individual switch. Turning it back on blocks every site that is
  switched on. Adding a new site or switching an off site back on also turns
  the master switch on so it takes effect immediately.

### What actually blocks

- **`/etc/hosts`** maps every active hostname to `0.0.0.0` and `::`, covering
  Chromium, Chrome, Firefox and other apps that use the system resolver. The
  resolver cache is flushed after each change. Unrelated hosts entries are never
  touched; the previous file is backed up under
  `/var/lib/focusblock/hosts.backup` and writes are atomic.
- **Chromium and Google Chrome `URLBlocklist` policy**: the helper writes a
  managed policy containing the active presets (domain-wide, including rotating
  `googlevideo.com` and `twimg.com` hosts) and each enabled custom domain. The
  policy is applied by Chromium/Chrome **without a browser restart**, usually
  within a few seconds, and blocks new requests even from already-open pages
  and cached connections. A YouTube video that is already playing stops once
  its buffered part runs out; reloading a blocked page shows Chromium's
  administrator-block page. Policies apply to incognito windows as well.
- If a blocked page is still visible after a change, reload the tab. Other
  browsers (for example Firefox) use `/etc/hosts`; already-open tabs there may
  keep an existing connection until reloaded or restarted.

### Hidden permanent sites

- Press **F9** anywhere in the window to open the hidden section. It is not
  listed in the Shortcuts dialog.
- Focus Block first asks for your **app password** (if none exists yet, it asks
  you to create one first). A wrong password keeps the section hidden.
- Once unlocked, the left side shows **Hidden permanent sites** instead of the
  normal block list. Add any domain or link there, or **Remove** entries. Every
  view or change is checked by the helper with the app password.
- Hidden sites are **always blocked**, even when the Blocking master switch is
  off or no normal site is switched on. They are included in `/etc/hosts` and in
  the Chromium/Chrome `URLBlocklist` policy.
- Press **Hide** or **F9** again to lock the section. The password is kept only
  in memory while the section is open, never saved in plaintext, and is
  forgotten when you hide it or close the app.
- A fresh install (and older saved state migrated on first launch) starts with
  19 preloaded permanent sites from the list you supplied. It is hidden from
  the window, not encrypted from the system: anyone
  who can read `/etc/hosts` or the browser policy file can see the domains, but
  only the app password can change them through Focus Block. There is no normal
  toggle or Remove control for them outside this section.

### App password

- The password is **optional at first**. Create it with **Set password** in the
  header, or you will be asked for it the first time you start a focus session.
  Cancelling leaves the app usable for ordinary blocking.
- One app password is used for all focus sessions. It is not your Linux login
  password and never leaves this machine.
- Only a salted **Argon2id** hash (19 MiB, 2 passes, 32-byte tag) is stored in
  `/var/lib/focusblock/state.json`. The helper never includes it in a response.
- The password must be 4–128 bytes.
- To change it, open **Password** (or **Set password**) and enter the current
  password plus the new one twice. Without the current password it cannot be
  changed from the app. Changing it keeps an active focus session running; the
  new password applies to the next early unlock.
- There is no in-app "forgot password" bypass. Timed sessions still end on
  their own. For a forgotten password or a damaged state file, use the
  emergency recovery script below.

### Focus sessions

1. Switch on blocking and at least one site.
2. Use the **right-hand Focus Session timer**: pick **25**, **45**, **60** or
   **120** minutes, or **Custom…** to type any whole number from **1 to 1440**
   minutes (24 hours). Examples: 10, 20, 59, 90. The large timer figure shows
   the chosen minutes (25 by default).
3. Press **Start focus**. If no password exists yet, create one; the chosen
   session starts as soon as the password is saved.
4. While locked, the timer shows the live countdown. Sites cannot be switched
   off, the master switch cannot be turned off, custom sites cannot be removed,
   and preset switches cannot be turned off. Switching an already-off site on
   and adding new sites are still allowed because they make the block stricter.
   Closing or restarting the app does not end the session.
5. **Need more time?** Under the active countdown use **+15**, **+30**, **+1h**,
   or **Custom…** to add any 1–1440 minutes. Extending stacks on the current
   deadline, can be repeated, and needs no password. The countdown updates
   immediately and the old deadline no longer ends the session.
6. **Unlock early** asks for the app password. A wrong password keeps the
   session locked. The correct password ends the session, but your sites stay
   switched on until you turn them off.
7. When the timer reaches zero, the session ends automatically without a
   password, and the sidebar returns to the timer figure.

**Password** and **Shortcuts** are the two links at the bottom of the sidebar.

The timer is enforced by the root helper, so changing the app's files as your
normal user cannot release it. As with any local tool, someone who can run
arbitrary commands as root can bypass it (see *Recovery*). It is a commitment
device, not an unbreakable security boundary.

### Bar lock indicator

- The **Focus Block** bar widget sits on the top Omarchy bar as a lock icon.
- While a focus session is active, the lock is **red**. When no focus session
  is active, the lock is **grey**.
- Left-click the lock to open Focus Block. The widget has no controls to stop
  or unlock a session.
- The app publishes the helper's session state and deadline to
  `~/.local/state/focusblock/session.json` whenever it syncs with the helper.
  The widget reads that display-only cache and turns grey once the deadline
  passes even if the app window is closed; the root helper remains the source
  of truth.
- Because the deadline is cached in your state directory, the indicator stays
  accurate after closing the app window and logging out. Emergency recovery
  clears the cache too.
- If you use a custom `XDG_STATE_HOME`, the widget follows it as well.

### Keyboard shortcuts

| Keys | Action |
| --- | --- |
| `F1` | Show or hide the shortcuts dialog |
| `F9` | Open the hidden permanent-sites section (asks for the app password) |
| `Esc` | Close the open dialog |
| `Tab` / `Shift+Tab` | Move keyboard focus between controls |
| `Enter` | Add the typed website / set the custom timer / submit a dialog |
| `Space` | Activate the focused switch or button |
| `Ctrl+Q` | Quit Focus Block |
| Type / `Backspace` | Edit the focused text or password field |

Password fields are custom masked inputs: the window draws one bullet per
character and handles text, Backspace, Space, Enter, Tab and Escape itself.
Each password field has a **Show / Hide** button inside it; Show reveals what
you typed and keeps focus in the field so typing can continue. Tab moves
between password fields and skips the Show/Hide button. Closing a dialog
clears the fields and resets them to masked. Focus moves into the first
password field (or the minutes field for a custom time dialog) when it opens.

## How it works

- **`core.blood`** — pure rules: URL/domain normalization (including IDNA via
  `std.url.domain_to_ascii`), the YouTube and X host presets, custom host
  expansion, switched-off custom lists, URLBlocklist domain sets, marked
  hosts-section rendering and validation, Argon2id record creation and
  constant-time verification, countdown formatting, and the persisted state
  shape, including the hidden permanent list.
- **`helper.blood`** — the privileged JSON service. Operations are `status`,
  `apply`, `setup_password`, `change_password`, `start_session`,
  `extend_session`, `unlock_session`, `hidden_status`, `hidden_add` and
  `hidden_remove`. It validates every request, normalizes custom and
  switched-off domains, refuses any change that would unblock an active focus
  session, extends deadlines without a password, backs up `/etc/hosts`, writes
  atomically, rolls hosts back if saving state fails, syncs the
  Chromium/Chrome policies, and calls `resolvectl flush-caches` after applying.
  Hidden operations verify the app password every time; permanent sites are
  always included in hosts and browser policies. Older saved state without the
  master/custom switches or the hidden list is migrated on load without losing
  the password, sites or session deadline, and the hidden list starts with the
  supplied default domains; a brand-new state is seeded with the same list.
  On launch, `status` also reconciles `/etc/hosts`, state and policies so
  migrations take effect immediately.
- **`backend.blood`** — the UI's only route to the helper, as a replaceable
  Blood service. `Backend.Live` runs `/usr/bin/sudo -n -- /usr/local/libexec/focusblock/helper`
  and passes the JSON request on stdin. It also atomically publishes the
  display-only session deadline (`active`, `lock_until`) to
  `$XDG_STATE_HOME/focusblock/session.json` (default
  `~/.local/state/focusblock/session.json`) for the bar widget; tests use a
  temporary path through the same service.
- **`share/omarchy/plugins/shriar.focusblock/`** — the Omarchy bar widget
  (`BarWidget.qml`): watches that cache with `FileView`, shows a red lock
  while a session is active and a grey lock when idle, and opens Focus Block
  on click.
- **`theme.blood`** — the app's palette from the
  [blood-lang.org](https://blood-lang.org/) website theme: near-black ground
  (`#090909`), warm off-white text (`#f2f2f2`), blood-red accent (`#dc1f3a`),
  maroon selection (`#2a1626`), sharp corners, plus matching success/warning/
  info colours. The older Omarchy colour-file parser remains for the theme
  tests but the window always uses the Blood website palette.
- **`ui.blood`** — one minimal two-pane Blood window: on the left, the header
  with the Blocking master switch, the unified block-list card (every row has a
  switch and custom rows also have Remove), the add-site field and a slim
  feedback line; on the right, the Focus Session timer with a large minutes
  figure (25 by default), quick chips, Start focus, and the active countdown
  with add-time chips and Unlock early; below it, Password and Shortcuts links.
  View state is a single `State`; messages are handled by `update`; helper
  calls go through the `Backend` service.
- **`ui_tests.blood`** — drives the real `update`/`draw` with a temporary
  `TestBackend` layer that runs the real helper handler against temporary files
  and a fake clock, including headless window hit targets, focus commands,
  typed password/time entry, Tab, Enter and Escape.

Focus Block does not edit `/usr/share/omarchy/` and does not use a browser
extension or proxy.

## Recover or uninstall

Emergency recovery (run from a terminal; asks for your sudo password):

```bash
./scripts/recover.sh
```

This ends any focus session, clears the app password/state (including the
hidden permanent list), removes Focus Block's marked section from `/etc/hosts`
and deletes its browser-policy files while keeping the app installed. It leaves
a clean empty saved state, so the preloaded hidden list is not restored on the
next launch; only a fresh install after a full uninstall seeds it again.

Full removal:

```bash
./scripts/uninstall.sh
```

This clears the managed hosts block and policies (even if a focus session was
locked) and removes the helper, sudoers rule, helper state, app, icon,
launcher entry, the bar timer cache and the Omarchy bar plugin.

## Honest limits

- `/etc/hosts` matches exact hostnames. For Chromium and Chrome, the
  `URLBlocklist` policy covers a custom or hidden domain and all its subdomains;
  other browsers still rely on the exact hosts entries (`domain` and
  `www.domain`), so other subdomains of arbitrary custom or hidden sites may not
  be blocked there. The YouTube and X policies list their important hosts
  explicitly.
- The hidden section hides sites from the window; it does not encrypt them from
  someone who can inspect `/etc/hosts`, the browser policy file or the root-only
  state file. Changes through Focus Block always require the app password.
- A page or video that is already loaded may finish its buffered content or
  finish an ongoing in-page task before the policy cuts it off. Reloading the
  tab always shows the block in Chromium/Chrome; other browsers may need the
  tab closed.
- Blocking YouTube's `googlevideo.com` hosts can also stop some video playback
  in Google Drive/Photos. Blocking X's `t.co` stops t.co links everywhere.
- A browser configured to ignore `/etc/hosts` and managed policies, a
  VPN/Tor/hardcoded DNS setup, or editing `/etc/hosts` / the policy files as
  root can bypass the block. On this machine, Chromium,
  `/usr/bin/chromium --headless`, and `getent` were verified to fail for blocked
  hosts while other sites still resolve.
- Blood is early pre-alpha (v0.0.24) and its cryptography is unaudited. Use a
  password unique to this app.
- The helper's password is an app-level commitment lock, not root
  authentication. Anyone with `sudo` can use `scripts/recover.sh`.
- The UI is English-only and drawn by Blood's GPU UI, not Qt; it uses the
  blood-lang.org dark black/off-white/blood-red palette with sharp corners
  rather than following Omarchy's desktop palette or shell widgets.

## License

MIT — see `LICENSE`.
