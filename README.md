# dotfiles

Modular dotfiles managed with **GNU Stow**, with `install.sh` / `uninstall.sh` for a zero-to-hero setup or a full reset on fresh Linux / Ubuntu installations.

---

## What's Included

- **Shell (managed)**: Fish (`~/.config/fish`), installed through **mise** (`aqua:fish-shell/fish-shell`), not apt or brew — the `latest` path (`~/.local/share/mise/installs/aqua-fish-shell-fish-shell/latest/fish`) is stable across upgrades, so `chsh`, `/etc/shells` and herdr's `default_shell` keep pointing at it. Split in two: **`conf.d/env.fish`** runs on the startup of every fish process and holds PATH, tool activation and exported vars — mise, brew, pnpm, `$EDITOR`, the `FZF_*` defaults, `ATUIN_NOBIND`, `TEALDEER_CONFIG_DIR`; **`config.fish`** opens with `if not status is-interactive; exit 0` and holds everything that only matters at a prompt — starship, the zoxide/fzf/atuin bindings, abbreviations, aliases and the helper functions
  - **There is no `profile.fish`. fish 4 does not read one.** It existed in fish 3.x, and every other shell still has such a file, so writing one looks right and silently does nothing. Measured on the fish 4.9.3 this machine runs: `fish -c`, `fish -l -c` and `fish -l -i` under a pty all run `config.fish` only, and `__fish_config_files` does not list `profile.fish`. The 4.9 docs agree — the configuration-files section documents conf.d snippets and `config.fish` and points at `status is-login` instead
  - The failure mode is not subtle. With the environment in a `profile.fish` that nothing reads, every fish lost mise and brew from its PATH, so `brew` and even `fish` itself stopped resolving. WSL's interop re-imports a PATH that already contains the mise directories, which hides the breakage for mise-managed tools; brew's own `/home/linuxbrew/.linuxbrew/bin` is not in the Windows PATH, so brew was reachable *only* via the `brew shellenv` eval that had stopped running
  - `env.fish` is named so that conf.d's filename ordering puts it after `catppuccin.fish` (which sets `$FZF_CATPPUCCIN_OPTS` that it reads) and before `key-bindings.fish`. A numeric prefix would move it first and silently empty `FZF_DEFAULT_OPTS`
- **Package managers**: `apt` for the base system, **Homebrew / Linuxbrew** for `mise` only, and `mise` for everything else — `fish`, Node.js and pnpm included
- **CLI Tools (via `mise`)**: `atuin`, `bat`, `btop`, `chafa`, `delta`, `eza`, `fastfetch`, `fd`, `fzf`, `gh`, `go`, `herdr`, `hunk`, `jq`, `lazygit`, `neovim`, `pi`, `ripgrep`, `rust`, `starship`, `superfile`, `tealdeer`, `ttt`, `uv`, `zoxide` — plus `llmfit`, `models` and `oh-my-pi`. `node`, `pnpm` and `vite+` are **not** here; see below
- **Python**: `uv` (via `mise`)
- **Terminal Workspace & Emulators**:
  - `herdr` (`~/.config/herdr/config.toml`) with custom keybindings, tabs, and Catppuccin theme
    - **Agent integrations are installed, not stowed.** `herdr integration install <agent>` writes a hook (a pi/omp extension, a claude/codex hook, an opencode plugin) that reports idle/working/blocked into the sidebar, and herdr **rewrites that file on every install** — which is why it is deliberately untracked. `install.sh` section 8 installs the integration for every agent that is actually on the machine (`pi`, `omp`, `claude`, `codex`, `opencode`); without it that agent shows as `unknown` forever. `herdr integration status` lists what is current, outdated or missing
    - **`hc` (herdr-core) is not installed here.** It is the desktop app's headless core, a different program from the TUI, and it has no public Linux installer: the Windows client pushes it over with `hc machine add linux --install` and it updates itself with `hc update`. `install.sh` reports what it finds and never fetches a second copy
  - `wezterm` — **Windows-only**. `wezterm/.wezterm.lua` is kept in the repo for reference (WSL domain, pwsh `default_prog`, Acrylic backdrop) but is **not stowed** and wezterm is **not installed** on Linux.
- **Editor**: `ttt` is the default (`$EDITOR`, `$VISUAL` and git's `core.editor` are `ttt --new-window`; `vim`/`nvim` open it). Its `settings.json` is the `ttt` stow package, copied from the live config: Dracula, nerd-font icons, `reuseWindow` on. `reuseWindow` makes a plain `ttt file` return at once, so anything that waits for an edit needs `--new-window`. ttt rewrites the file when you press Apply in its settings form; the symlink may be replaced by a real file, so copy it back into `ttt/.config/ttt/` to keep it. The fresh setup below stays as the fallback.
- **Editor**: `fresh-editor` (`~/.config/fresh`) with the Catppuccin theme package, the `color-highlighter` plugin, a `dotfiles-fresh-language` grammar, vi mode enabled at startup, and a **"Toggle vi mode"** command in the palette (Ctrl+P)
  - **`ttt`** ([eugenioenko/ttt](https://github.com/eugenioenko/ttt)) is the second one, from `mise` — no config managed, and it is not `$EDITOR`. It ships **bare per-OS binaries**, not archives, so the mise entry is `github:eugenioenko/ttt` with `rename_exe = "ttt"`: the asset is `ttt-linux-amd64`, and without the rename the tool would install under that name and never answer to `ttt`. The `ubi:` backend also handles it, but ubi is deprecated (removed in mise 2027.1). Upstream's `install.sh` is not used — it drops a second copy in `~/.local/bin`, which mise's shims shadow but which is still the binary you get when mise is not active
- **mise config (managed)**: [`mise/.config/mise/config.toml`](mise/.config/mise/config.toml) is stowed to `~/.config/mise/config.toml` and is the single source of truth for what gets installed — `install.sh` runs a bare `mise install` and declares no tool list of its own. Everything is pinned to `latest`. Add a tool by adding a line here and re-running; note that removing a line does **not** uninstall the tool (see below)
- **Node.js & Package Managers**: plain **mise** tools. `mise/config.toml` declares `node` (lts) and `pnpm`. The `viteplus` mise tool is vite+'s project-local CLI (`vp create/dev/build/check/test`); it has no `vp env` and uses the `node` on PATH. vite+'s global CLI is not used, so there is no vite+ shim directory or managed-mode config
- **Theme**: Catppuccin Macchiato is the source of truth (defined once in `wezterm/.wezterm.lua`). `bat` uses it directly (`bat/.config/bat/config`), `fzf` gets an equivalent palette via `fish/.config/fish/conf.d/catppuccin.fish`, and `omp` uses its built-in `dark-catppuccin` — that one is **Mocha**-flavoured, since omp ships no Macchiato and `grep -c macchiato` over its dist returns 0.
- **AI Coding Agents**:
  - `omp` (via `mise` as `github:can1357/oh-my-pi`) — **narrowly** stowed: only `~/.omp/agent/config.yml`, `~/.omp/agent/AGENTS.md`, `~/.omp/plugins/package.json` and `~/.omp/agent/extensions/opencode-zen-fix.ts`. Everything else in `~/.omp` (sessions, run, logs, cache, `stats.db`, `install-id`, plugin `node_modules`) stays per-machine.
  - `opencode` — a **mise** tool, on the **npm** backend (`opencode = { version = "latest", allow_builds = ["@opencode/cli"] }`). It used to be a Homebrew formula because the `aqua:anomalyco/opencode` entry pinned 1.18.34 with no channel for the current release; npm tracks upstream (2.2.6 here) without needing brew at all. `install.sh` still drops the stale aqua registration when it finds one, since a leftover aqua shim would shadow the npm one. Config **not** managed
  - `claude-code` and `codex` — mise tools too, both on their own backends. Nothing of theirs is tracked: only `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md` are linked, out of the `agents` package
  - `pi` (`aqua:earendil-works/pi`) — installed via `mise`. **Narrowly** linked: only `~/.pi/agent/settings.json` (which is what declares its `packages` — `pi-commandcode-provider`, `opencode-pi`, `pi-web-access`), `~/.pi/agent/mcp.json` and `~/.pi/agent/AGENTS.md` (the pointer into the shared instructions). It is **not** stowed: `stow pi` would link `~/.pi` as one directory on a machine that has never run pi, and every session, credential and cache pi writes there would land in this repo. Everything else under `~/.pi` stays per-machine — `auth.json`, `trust.json`, the regenerated `commandcode-models.json`, `npm/`, `sessions/`, and `agent/extensions/`
    - **Extensions are installed, not just declared.** `settings.json` naming three packages does not fetch them: pi installs the npm packages into `~/.pi/agent/npm/node_modules`, and nothing in the config does that. `install.sh` section 10 runs `pi update --extensions --approve` after linking the config, which is why a fresh machine ends up with the packages rather than a config promising them. `upd pi` runs the same command as the update half
    - **`agent/extensions/*.ts` is deliberately not tracked.** `herdr-agent-state.ts` says in its own first line that herdr installs and overwrites it, and the three `orca-*.ts` files are tagged `@orca-managed-pi-extension`. Both tools rewrite those files on install, so tracking them is how this repo's tree gets clobbered — the same reason herdr's opencode and omp integration files were dropped from stow. Custom extensions belong beside them
- **Terminal Markdown**: `glow` — [config](glow/.config/glow/glow.yml) stowed, no env var needed since `~/.config/glow/glow.yml` is glow's own default path. Every value in it is glow's default, tracked so the file is not machine state: glow creates it on demand, and without it a fresh machine silently gets whatever the installed version defaults to. `style` is left at `"auto"`, which is what the live config said — worth revisiting, since it does not always resolve to a background colour and the rest of this setup uses Catppuccin Macchiato
- **Cheatsheets**: three tools, wired to different sources
  - **`tealdeer`** (`tldr`) — config stowed. Its page cache (`~/.cache/tealdeer/tldr-pages`, ~7400 pages) is machine state and is not managed
  - **`navi`** — [config](navi/.config/navi/config.yaml) stowed, and it sets `client.tealdeer: true`, which is load-bearing. Without it `navi --tldr <q>` shells out to `tldr <q> --markdown` and dies, because the installed `tldr` is tealdeer, which has no `--markdown` (`error: unexpected argument '--markdown' found`). tealdeer's equivalent is `-r/--raw`, and the flag makes navi call tealdeer correctly. Cheatsheet repos are cloned into `~/.local/share/navi/cheats/<owner>__<repo>` — **`navi repo add` is broken in 2.24.0** and is not used (it clones fine, then fails its copy step with `the source path is neither a regular file nor a symlink to a regular file`, because `std::fs::copy` cannot copy a directory). That directory is machine state, not stowed
  - **`television`** (`tv`) — config stowed, **no channel files**: `install.sh` runs `tv update-channels`, which fetches upstream's full set, and that set includes upstream's own `tldr` channel.
    - **Channel tools are swapped for ours**: [scripts/patch-tv-channels.py](scripts/patch-tv-channels.py) rewrites five channels after every `update-channels` — `ls`→`eza`, `cat`→`bat`, `df`→`duf`, and `cat README \| less`→`glow`. `dust` is not used by any channel. Channels affected: `dirs`, `zoxide`, `mounts`, `node-packages`, `python-venvs`. Note this is *not* fish's `abbr`: tv runs channel commands through `/bin/sh`, verified by probing `$0` from inside a channel, so the `du`→`dust` / `df`→`duf` abbreviations in `config.fish` never apply there. Patching rather than stowing is deliberate — `update-channels` skips channels already on disk, so a tracked channel file would be frozen at the upstream version it was copied from and would never receive upstream fixes. Each substitution is matched against the *parsed* TOML value and reported loudly (non-zero exit) if upstream has reworded it, so a channel cannot silently keep `ls`. Needs Python 3.11+ for `tomllib`; a missing or older `python3` leaves channels on upstream's tools and says so.
    - This repo used to ship a hand-written `tldr` channel that read the tealdeer page cache; it was removed once it was confirmed upstream ships one, since a tracked file would shadow upstream's. The stowed config.toml registers `tldr` as a channel trigger, so pressing tv's trigger key while running `tldr` opens the picker.
    - `cable/` is machine state. A `cable/` symlink left dangling by removing a tracked channel makes `tv update-channels` fail outright (`Error: No such file or directory`), and `stow` does not clean it up, so `install.sh` removes broken links in `cable/` first
- **`e` / `e.` → FilePilot**, not Windows Explorer. An `abbr`, matching the PowerShell profile on the Windows side, so the expansion is visible on the command line before it runs. FilePilot is a Windows app reached through WSL interop and is handed the same argument Explorer got — `explorer.exe .` works only because Explorer resolves the WSL cwd itself, and FPilot.exe resolves it the same way. **No `wslpath` conversion**: converting would hand FilePilot a Windows path it could not read back into WSL.
  - Resolved by `command -q FPilot.exe`, falling back to `explorer.exe`. There is deliberately **no path-based fallback**: it would need the *Windows* username, and `$USER` here is the Linux one (`cmmhero`, not `CMM`) while `$LOCALAPPDATA` is not exported into WSL at all — both attempts build a path that does not exist. Interop already carries the Windows `PATH` entries in, so an installed FilePilot is on `PATH` and the check catches it.
- **`du` → `dust`, `df` → `duf`**: `abbr`, with `du-real` / `df-real` escape hatches. Overriding `df` is the riskier of the two, since `df`-output-parsing scripts will break on `duf`
- **SSH**: **not managed, deliberately.** `~/.ssh/config` is a plain local file and must never be added to this repo. It carries host IPs and key filenames, which is infrastructure detail with no business in a public repository. An earlier version of this file *was* committed here and had to be purged with a force-push; because GitHub keeps an orphaned commit readable by its SHA until garbage collection, the contents stayed retrievable afterwards even though the file vanished from `main`. Treat anything host-specific as local-only and share structure, never hosts.
  - The one piece worth copying onto a new machine is a `linux` host entry pointing at `127.0.0.1:2222`. Herdr exposes this distro as the `linux` machine, and sshd binds `0.0.0.0:2222` while `127.0.0.1` inside the distro is the distro itself — so the same entry works from Windows and from inside WSL. Without it, `ssh linux` fails here with `Could not resolve hostname linux`, because only the Windows side had one. Use `StrictHostKeyChecking accept-new` rather than `no`: it records the key on first connect and still verifies it afterwards, so a later MITM is caught.
  - **[scripts/ssh-server.sh](scripts/ssh-server.sh) is what `install.sh` runs** (section 8b, WSL-gated, skipped under `--config-only`) — it installs `openssh-server`, puts sshd on 2222 through `sshd_config.d/10-port.conf` plus an explicit `ssh.socket` drop-in, guarantees `/run/sshd` with a tmpfiles rule, and validates with `sshd -t`. It is also the repair tool: `sudo bash scripts/ssh-server.sh --port 2222 --user "$USER"` after anything looks wrong. Gated on WSL on purpose — the 2222 port and the socket arrangement exist because of the WSL/Windows boundary, and an ordinary Ubuntu box wants 22 on its own interface. The Windows-side pieces (`.wslconfig` with `instanceIdleTimeout=-1` / `localhostforwarding=true`, `wsl --shutdown`, `herdr machine add linux`, `hc machine add linux --install`) cannot be done from inside the distro
  - **[wsl/setup-ssh.sh](wsl/setup-ssh.sh) is the fresh-distro bootstrap** — the same job plus the parts that only matter on a box that has never been provisioned: `systemd=true` in `/etc/wsl.conf` (rewriting only `[boot]`, so a `[user] default=` survives), host keys, the Windows public key in `authorized_keys`, and the `Host linux` block. Idempotent; each step checks before it writes. Run it first on a brand-new distro — `ssh-server.sh` refuses to do anything until systemd is PID 1, which `wsl.conf` only fixes after a `wsl --shutdown`. Flags: `--pubkey`, `--pubkey-only` (writes `PasswordAuthentication no`; off by default, since a lockout with the wrong key is unrecoverable from a closed session), `--no-ssh-config`.
    - **Why the port lands on 2222 with one file, not two**: `/etc/ssh/sshd_config.d/10-port.conf` is normally enough. Ubuntu's `sshd-socket-generator` reads that `Port` and emits the matching `ListenStream` into `/run/systemd/generator/ssh.socket.d/addresses.conf` on every `daemon-reload`, overriding the `ListenStream=0.0.0.0:22` baked into `/usr/lib/systemd/system/ssh.socket`. Both scripts check `systemctl show ssh.socket -p Listen` rather than assuming, and `ssh-server.sh` writes an explicit `/etc/systemd/system/ssh.socket.d/override.conf` on top: the generator's output has been measured coming up on 22 instead, and a lone `ListenStream=2222` binds IPv6 only. The override therefore resets the list with a bare `ListenStream=` and then states both `0.0.0.0:2222` and `[::]:2222` — without the reset, the generated 22 stays bound alongside it, and without the IPv4 line the address Windows actually connects to is dead.
    - **Autostart is `ssh.socket`, not `ssh.service`**: `ssh.service` is left `disabled` and is pulled in by the socket on the first inbound connection. Keeping it running needs nothing extra — the distro unit already carries `Restart=on-failure` with `RestartPreventExitStatus=255`. The socket must be restarted with the **service stopped first**: once a connection has arrived, sshd holds the port itself, and restarting the socket underneath it fails with a bare "Job failed".
    - Windows `.pub` files are CRLF-terminated, so a key read from `/mnt/c/Users/*/.ssh/id_ed25519.pub` carries a trailing `\r`. Compared verbatim it never matches an existing LF line, and the script appends the same key on every run. It matches on key type + blob instead (so a re-tagged comment still counts as present) and validates with `ssh-keygen -l` before writing.
- **Atuin (history)**: the config is stowed; everything that is not a file is [scripts/sync-atuin.sh](scripts/sync-atuin.sh), the counterpart of `dotfiles-win/sync-atuin.ps1`. It runs the sync, re-points every agent's hook and MCP entry at the *current* atuin binary (`mise upgrade atuin` moves the version directory, so a stale absolute path silently records nothing), and imports agent threads. **Thread capture is switched on, not assumed**: `atuin config enable threads` runs when it is off, and the import that follows ignores `--no-import`, because capture only records from the moment it is enabled and the existing transcripts are the one backlog that never comes back. `install.sh` imports on a real install and passes `--no-import` only under `--config-only`; `upd atuin` imports too
- **Usage (`usage`, `usage tui`, `usage web`)**: token and dollar totals for every coding agent on the box (Claude Code, Codex, opencode, pi, omp), merged from per-host snapshots and priced from OpenRouter. `usage web` serves a T3-style dashboard on `http://127.0.0.1:8787` with range chips, a Cost/Tokens switch, host and provider filters, a daily chart, a year heatmap and a breakdown by model, day, project or host; `--port`, `--no-open` and `--offline` are the flags. It is the `usage` stow package: a launcher at `~/.local/bin/usage` plus a vendored copy of the tool in `~/.local/share/usage-cli`. The tool is written once in `dotfiles-win`, so [scripts/sync-usage.sh](scripts/sync-usage.sh) refreshes the copy (`--check` reports drift). Snapshots land in `~/Usage` (or `$USAGE_DIR`). [scripts/usage-timer.sh](scripts/usage-timer.sh) is the daily background collection (the counterpart of `sync-usage.ps1`): a systemd user timer with `Persistent=true`, or a crontab line without a user session; `install [HH:MM]`, `uninstall`, `status`, `run`. `install.sh` schedules it. `usage sync` is the same pass as `usage collect`, by hand. `usage web install` writes a systemd user service, `usage-web.service`, that serves the dashboard on `http://127.0.0.1:8787` and restarts it if it stops (`status`, `start`, `stop`, `restart`, `uninstall`; `install.sh` runs `install`; `sudo loginctl enable-linger $USER` keeps it up after logout). The page also has a **Limits** tab (Claude Code's live plan windows from Anthropic's usage endpoint, Codex's from its last session log, Antigravity's weekly quota from `agy -p /usage`, balances for key-based providers, and the same for the other machines in `USAGE_REMOTE_HOSTS` over ssh; each distinct provider is shown once and a Machine dropdown picks one host's own view; only for tools that are installed). Antigravity conversations (`~/.gemini/antigravity-cli`) are collected as the `antigravity` source and a **Threads** tab that browses and searches `atuin threads` and prints the exact resume command.
- **Skills**: one store, every harness. `~/skills` (CMMhero/skills) is cloned and every skill in it — hand-written at the top level, `skills add` installs under `external/` — is symlinked into `~/.agents/skills`, `~/.claude/skills`, `~/.config/opencode/skills`, `~/.pi/agent/skills` and `~/.codex/skills`. [scripts/sync-skills.sh](scripts/sync-skills.sh) is the reconciler: it pulls, **adopts** anything that `skills add` wrote as a real directory into `external/`, links the result everywhere, prunes links whose skill is gone, and can `--push` what it adopted. It runs from `install.sh` (section 10b, including `--config-only`), from `upd skills`, and from the `skills` fish function after `add`/`remove`/`update` — so `skills add <pkg>` needs no follow-up, and the Windows machine gets the same skill from the same repo. This is the counterpart of `dotfiles-win/sync-skills.ps1`; both edit the same git checkout.
- **Tailscale + T3 Code (as a remote environment)**: this distro runs a headless `t3` server and is paired into the T3 Code desktop app on Windows, so agents started here run on Linux. [scripts/tailnet-t3.sh](scripts/tailnet-t3.sh) is the whole setup and the repair tool: Tailscale from its own apt repo, `tailscaled` enabled, `--accept-dns=false` with the tailnet names pinned into `/etc/hosts` (the tailnet resolver upstream has been dead on this fleet, which takes apt, the t3 installer and the Serve certificate down with it), the t3 nightly via its installer, `t3 service install` for the user unit, `t3 up --no-connect --lan --yes`, the `~/.t3/userdata/settings.json` keys pairing needs (`linkedEnvironmentsEnabled`, a provider instance, a default model), and `tailscale serve --bg http://127.0.0.1:3773`. `install.sh` runs it as section 10c, except under `--config-only`; `--check` reports without changing anything, which is what to run when pairing is refused or an agent dies on `getaddrinfo`
  - **Port 3773**, not 3774: Windows owns 3774, and `localhostforwarding=true` in `.wslconfig` mirrors WSL listeners onto the Windows localhost, so sharing a port would collide. **No T3 Connect**: it caps a free account at three machines and this fleet is five, so Tailscale carries the traffic instead
  - **`t3 pair --tailscale` is not used.** It shells out to `tailscale serve` without sudo and fails with `TailscaleServeFailedError`, so Serve is configured by the script and pairing uses plain `t3 pair`
  - **Provider credentials are not in `auth.json`.** `opencode` 2.x keeps them in the `credential` table of `~/.local/share/opencode/opencode.db`, and a host with none answers every turn with `Free usage limit reached`. The script reports that rather than copying secrets around; run `opencode auth login` here, or transplant the rows from another host
- **Global agent instructions**: the `agents` package is stowed, carrying `~/AGENTS.md` and the per-harness pointers (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.clinerules/global.md`, `~/.cursorrules`); the pi and omp pointers are linked out of their own packages (above). This is the **same `AGENTS.md` file the Windows box deploys with chezmoi** — one file, two mechanisms. It is therefore written with `~`-relative paths only: no `C:\Users\...` and no `/home/cmmhero`, since either would be wrong on the other machine. `~/.claude/CLAUDE.md` pulls the file in with `@~/AGENTS.md`, which Claude Code expands. Each harness's own state dir (`.claude/skills`, `.omp/agent/sessions`, …) stays per-machine; only the instruction files are linked.

---

## Quick Start on a Fresh Ubuntu Machine

One-liner (clones or pulls the repo, then installs everything):

```bash
curl -fsSL https://cmmhero.top/dotfiles | bash
```

Or manually:

```bash
if [[ ! -d "$HOME/dotfiles" ]]; then
  git clone https://github.com/CMMhero/dotfiles.git "$HOME/dotfiles"
else
  cd "$HOME/dotfiles" && git pull --ff-only
fi

cd "$HOME/dotfiles" || exit 1
./install.sh
```

The script will, in order:
1. Install the apt base essentials: `git` and `stow`.
   This runs **before** the clone, because the `curl | bash` entry point may run
   on a machine where nothing is installed yet -- which is why the clone cannot
   come first.
2. Clone the repository (or pull, if it already exists).
3. Install **Homebrew (Linuxbrew)** if it is missing, then install any missing
   `mise` formula. `mise` is deliberately no
   longer bootstrapped with `curl https://mise.run | sh` — that dropped a second
   `mise` into `~/.local/bin` that could shadow or be shadowed by brew's copy
   depending on PATH order, and `uninstall.sh` then had to delete it by hand. One
   `mise`, owned by brew. `opencode` is **not** here any more: it moved to mise's
   npm backend, which tracks upstream without brew's help.
4. Install every tool the [mise config](mise/.config/mise/config.toml) declares, with a
   bare `mise install`. The config is the **single source of truth** — there is no tool
   list in the scripts, because a hardcoded copy had already drifted from it
   (`llmfit` and `models` had been deleted from the script while the config still
   declared them, so a fresh machine would have installed a config promising tools the
   installer never fetched). The config is linked *before* `mise install` runs, not by
   the later stow step, so the install never reads an absent config.

   This step runs under `--config-only` too, unlike the package downloads around it.
   `upd dotfiles` is `git pull` then `install.sh --config-only`, and since `upd` runs
   its own mise step *before* the pull, `mise install` is the only thing that can pick
   up a tool upstream had just added — `mise upgrade` only moves versions that already
   exist.
5. Report `node` and `pnpm`, which mise installed in step 4, and clear leftover dangling shims from the old vite+-managed setup.

**Deleting a line from the config does not uninstall anything.** `mise install` only
adds, and the old shim keeps working — after removing the `fzf` entry, `fzf --version`
still answered `0.74.4` while `mise which fzf` reported it inactive. The entry only
stops the tool being tracked and updated; to actually drop it use `mise uninstall
<tool>`, or `mise prune`.

**If the config is missing, the install still completes.** The usual cause is a
checkout older than the `mise` package, and `./install.sh` deliberately does not
pull — so a stale tree is the expected way to hit it. In that case `install.sh`
warns, points at `git -C ~/dotfiles pull`, and skips only mise's tools. Every other
config, the login shell and the fish handoff still happen.

Steps 3 and 4 run **non-interactive and auto-accepting** — brew with
`NONINTERACTIVE=1`, `HOMEBREW_NO_AUTO_UPDATE=1` and `HOMEBREW_NO_ASK=1`, mise with
`MISE_YES=1`. A `sudo` password prompt is left intact on purpose.

The three brew variables are not interchangeable, and one of them is not optional.
Under `curl … | bash` there is no TTY, so mise's trust prompt would hang with nobody
to answer it — that is what `MISE_YES=1` is for. Homebrew's confirmation is the
opposite case: it checks only whether stdin and stdout are a TTY and consults no
environment variable, so it never hangs headless but blocks whenever a terminal *is*
attached. Measured, from a real terminal with `NONINTERACTIVE=1` set:

```
==> Would upgrade 2 outdated packages
==> Do you want to proceed with the upgrade? [y/n]
```

`HOMEBREW_NO_ASK=1` is the switch for it ("Ask mode is the default unless
`$HOMEBREW_NO_ASK` is set") and is set in `fish/.config/fish/conf.d/env.fish`, so a bare
interactive `brew upgrade` is covered too, not just the calls `install.sh` makes.

6. Point pnpm's global bin dir at `~/.local/bin`.
7. Back up conflicting files to `~/.dotfiles_backup/<timestamp>/`.
8. Stow the config packages listed in `STOW_PACKAGES`, then link `fresh` / `superfile` by walking them
   and `omp` / `pi` from a fixed file list — stow would link those app
   directories whole, and anything the tools write there would land in the repo.
9. Install pi's extension packages (`pi update --extensions`) and omp's plugins with `pnpm`, refresh
   fresh's package registry, and
   regenerate its API types.
10. Set fish as the default login shell.
11. Syntax-check every deployed `*.fish` file, then hand off to a fresh fish so
    the new config is live. The handoff is an EXIT trap, so it still runs if an
    earlier step aborts under `set -e`.

Re-running is safe. `./install.sh --config-only` deploys only the configs, which
is what `upd dotfiles` uses so it does not repeat the package work.

---

## Managing Stow Packages Manually

From within `~/dotfiles`:

```bash
# Stow all managed packages to $HOME (fresh / superfile / omp / wezterm excluded)
stow -v -R -t ~ fish git mise starship atuin bat btop fastfetch glow herdr hunk lazygit navi tealdeer television

# Stow a specific package (e.g., herdr)
stow -v -R -t ~ herdr

# Unstow a package
stow -v -D -t ~ herdr
```

`fresh`, `superfile` and `omp` are **not** stowed — `install.sh` links them
file-by-file instead. See the comment above `STOW_PACKAGES` for why. Stowing a
package that is also linked by hand does not work: stow refuses to adopt a link it
did not create, so it aborts with `existing target is not owned by stow` and exits
1.

---

## Updating an Existing Machine

```bash
cd ~/dotfiles && git pull --rebase --autostash && ./install.sh
```

Or, from any fish session, `upd dotfiles` — which does the pull, refuses to run
`install.sh` if the autostash left conflict markers, and passes `--config-only`
since it has already updated the packages itself.

Two flags are not optional here. Every config is a stow symlink, so editing one
in a live session writes straight into this repo and the tree is routinely dirty;
`--autostash` is what lets the pull succeed anyway. And `--ff-only` contradicts
`pull.rebase = true` in `~/.gitconfig`, which makes git refuse outright.

### `upd` — one command for all of it

```fish
upd                        # everything
upd apt                    # or any one of:
upd brew dotfiles mise pi omp skills atuin
```

`upd atuin` runs the full `scripts/sync-atuin.sh` — sync, hooks, and the thread
import — while `upd dotfiles` reaches the same script through
`install.sh --config-only` with `--no-import`, because a pull is not a request to
re-read every agent transcript on disk.

`opencode`, `claude-code` and `codex` have no target of their own — all three are
mise tools, so `upd mise` covers them.

Order is apt → brew → **dotfiles** → mise → agents. apt and brew go first because
they are the slow system-package steps and the likeliest to fail, so a failure
there does not mask the rest. **dotfiles is no longer last**, and that is the fix
worth knowing about: `~/.config/mise/config.toml` is a symlink into this repo, so
it only reflects upstream once the pull has happened. With mise running first,
`mise upgrade` read the *old* config and the tools in the pulled one were then
left to `install.sh`'s `mise install` — every run updated mise's world from a
config one pull out of date and paid for a second pass to catch up. Pulling first
means one mise pass over the config the user actually just fetched.

That is also why the mise step is now `mise install` **and** `mise upgrade`, not
just `upgrade`: `upgrade` only moves versions that are already installed, so a
tool newly added to `config.toml` is invisible to it. `install.sh --config-only`
runs `mise install` immediately above against the freshly pulled config, so the
new tools are on disk by the time `mise upgrade` runs. `upd mise` on its own
still needs the install half — otherwise adding a tool to the config and running
`upd mise` would do nothing.

The **brew** step is `brew update`, then `brew upgrade`, then `brew cleanup`. The
order of the first two is not interchangeable: `upgrade` resolves against the
metadata `update` refreshes, so upgrading against stale metadata skips versions
that were already published when it last ran.

Everything is non-interactive and auto-accepting, because `upd` runs unattended
and a prompt with nobody to answer it just hangs: `apt` gets `-y`, brew runs with
`NONINTERACTIVE=1 HOMEBREW_NO_AUTO_UPDATE=1`, mise with `MISE_YES=1`, and pi/omp
get their approve flags. `sudo` may still ask for a password the first time.

The same brew environment is exported globally in `conf.d/env.fish`, so an
interactive `brew install` is non-interactive too — a licence or tap prompt in a
terminal you are watching is tolerable; the same prompt inside `upd` is not.
`HOMEBREW_NO_AUTO_UPDATE=1` is what stops brew silently re-running `brew update`
behind every other brew command; `upd brew` does it explicitly instead.

---

## send-local

Puts files an agent made into my Pictures and Downloads. Images and videos land in `Pictures\<machine>\<project>`, everything else in `Downloads\<machine>\<project>`. Outward only. Files stay queued in `~/.local/share/send-local` until the PC's copy matches by checksum.

| Runs on | Folder | How it gets there |
| --- | --- | --- |
| `cmmhero-dev` | `cmmhero-dev` | SSH to the Windows side of `cmm-pc`, then `it-ai` |
| `cmmhero-main` | `cmmhero-main` | Tailscale SSH to the WSL side of `cmm-pc`, then `it-ai`, which copies it across. Main holds no key for Windows. |
| WSL on `cmm-pc`, `it-ai` | `CMM-PC`, `NB-IT-AI1` | Straight copy into the Windows folders |

Both WSLs need `send-local` installed for main to deliver. Syncthing carries the two folders to the other devices. Native Windows agents use `~/.local/bin/send-local.ps1` from dotfiles-win.

```sh
send-local report.pdf screenshot.png
send-local --list    # still queued
send-local --project NAME old.png   # file it under NAME instead of the current repo
```

Not part of `install.sh`. Link it by hand, then start the retry timer:

```sh
cd ~/dotfiles
mkdir -p ~/.local/bin ~/.config/systemd/user
ln -s "$PWD"/send-local/.local/bin/send-local ~/.local/bin/
ln -s "$PWD"/send-local/.config/systemd/user/send-local.{service,timer} ~/.config/systemd/user/
systemctl --user daemon-reload && systemctl --user enable --now send-local.timer
```

## cliproxyapi (Claude accounts behind one localhost proxy)

[CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI) serves several Claude logins on `127.0.0.1:8317`, and T3 Code uses it as a second Claude provider. Anthropic's terms don't allow routing subscription logins through third-party tools, so only connect accounts you can afford to lose.

```sh
~/dotfiles/cliproxyapi/setup.sh
```

The script installs the pinned release, writes `~/.config/cliproxyapi/config.yaml` with fresh keys if there is none, links the user service and creates `~/.claude-proxy`, with `projects` linked to `~/.claude/projects` so atuin and the usage dashboard see proxy sessions. Keys and logins stay outside the repo. Later panel changes don't flow back to `config.example.yaml`.

**Log in**, once per account. Open the printed URL in a private window, then paste the failed `localhost:54545` address back:

```sh
~/.local/share/cliproxyapi/cli-proxy-api --config ~/.config/cliproxyapi/config.yaml --claude-login --no-browser
```

**T3 Code**, Settings, Providers, add a Claude provider:

| Field | Value |
| --- | --- |
| Display name | `Claude Proxy` |
| CLAUDE_CONFIG_DIR path | `~/.claude-proxy` |
| Env `ANTHROPIC_BASE_URL` | `http://127.0.0.1:8317` |
| Env `ANTHROPIC_AUTH_TOKEN` (sensitive) | the `sk-local-` key in `config.yaml` |

For usage limits, add a `cliproxy` usage limit source with URL `http://127.0.0.1:8317` and the key in `~/.config/cliproxyapi/management-key`.

**Another machine** uses this proxy instead of running its own: give it its own key under `access.api-keys` in `config.yaml`, link `~/.claude-proxy` as `setup.sh` does, and add the same T3 provider with `ANTHROPIC_BASE_URL=http://100.103.56.12:8318`.

**Web panel over Tailscale** (`/management.html`, same management key):

```sh
sudo tailscale serve --bg --https=8443 http://127.0.0.1:8317
sudo tailscale serve --bg --tcp=8318 tcp://127.0.0.1:8317   # by IP, for devices without MagicDNS
```

**Account priority and weight** are saved in each login file under `~/.config/cliproxyapi/auth/`, so set them in the panel after logging in. Weights apply only with the `weighted-round-robin` strategy. A Team premium seat has 5x the session limit of a standard seat.

## Uninstall / Reset to Default

`uninstall.sh` reverses everything `install.sh` did, in the reverse of the order
`install.sh` set things up: with `--purge`, mise's tools are removed **first**,
while `~/.config/mise/config.toml` is still linked, and only then are the configs
unstowed. (`mise uninstall --all` turns out not to need the config — a dry run
found the same 54 tools with it present and deleted — so this is about not
depending on that staying true, not about fixing a failure.)

```bash
# unstow all configs, restore the default login shell, delete the repo
./uninstall.sh

# also purge installed packages (mise tools, the mise + fish formulas,
# apt packages, global pnpm)
./uninstall.sh --purge

# non-interactive
./uninstall.sh --purge --yes
```

`--purge` removes the 30 mise tools, the `mise` formula, mise's data directories,
the apt base set (`git`, `stow`) and global pnpm
packages.

### The two commands it asks you to run

At the end, `uninstall.sh` prints `cd ~` and — if it just removed the `fish`
binary you were running from — `exec bash`. Both are things **you** must type in
your terminal. A script cannot do either one:

- `cd` is a shell builtin, so a child process has no way to move its parent's
  working directory.
- `exec` replaces the *calling* process. A script's `exec` would replace the
  script, leaving you in a nested shell — `exit` would drop you back to the old
  one. Only `exec` typed in your own shell replaces it for real.

`install.sh` has the same constraint, and for the same reason: if it is run from
inside fish, it prints `Run this to pick up the new config: exec fish` instead of
exec'ing on your behalf. Run it from another shell and it will exec into fish for
you, since there is no fish to nest inside.

**fish is refused, on purpose.** The shell-restore step reads the *current* shell
out of `getent passwd`, so when that is fish the comparison matches and it
changes nothing — `install.sh` ran `chsh` without recording the previous value.
So `/etc/passwd` still points at the brew fish binary when the purge reaches it.
`uninstall.sh` detects that and declines to remove the formula rather than
leaving the account pointing at a path that no longer exists. Finish it by hand:

```bash
chsh -s /bin/bash   # or whatever your distro's default was
brew uninstall fish
```

**Agent data is never deleted.** `~/.pi`, `~/.omp`, `~/.opencode` and `~/.agents` hold session history, credentials and caches that outlive the packages. No flag removes them — `--purge-data` was removed and now exits with an error rather than silently doing nothing.

---

## Pushing to your Remote Git Repository

```bash
cd ~/dotfiles
git remote add origin git@github.com:CMMhero/dotfiles.git
git branch -M main
git push -u origin main
```
