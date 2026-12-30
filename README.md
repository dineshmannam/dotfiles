# dotfiles

This repository contains my macOS setup.
[GNU Stow](https://www.gnu.org/software/stow/) links the files into the home folder.
Each top-level folder is one Stow package.
The structure of each package is the same as the structure of `$HOME`.

| Package | Target | Contents |
| --- | --- | --- |
| `zsh` | `~/.zshenv`, `~/.config/zsh/` | The zsh configuration (`ZDOTDIR=~/.config/zsh`). Topic files are in `conf.d/`. The prompt is Powerlevel10k Lean. |
| `nvim` | `~/.config/nvim/` | LazyVim with the Go, Python, Terraform, YAML, JSON, Markdown and TypeScript extras, and the test extra. Go tests run with `-race`. |
| `aerospace` | `~/.config/aerospace/` | The AeroSpace tiling window manager, including a recording mode for screen shares. |
| `wezterm` | `~/.config/wezterm/` | The WezTerm terminal. It uses the Rosé Pine Moon colors, Hack Nerd Font and a transparent background. A window that does not have focus fades. |
| `herdr` | `~/.config/herdr/` | The herdr terminal multiplexer. It sets the key bindings for splits, panes and workspaces. |
| `agents` | `~/.agents/skills/`, `~/.agents/.skill-lock.json` | The agent skills (the `npx skills` store). Claude Code uses them through symbolic links. |
| `claude` | `~/.claude/CLAUDE.md` | The global Claude Code instructions. This file loads my preferences from a private repository. Change the path in this file to your own preferences file, or do not link this package. |

The `Brewfile` contains only the tools that I selected.

## Set up a new Mac

1. Install Homebrew from <https://brew.sh>.
2. Clone this repository to `~/dotfiles`.
3. Install the tools:

   ```zsh
   brew bundle --file ~/dotfiles/Brewfile
   ```

4. Move the existing configuration files to a different location, for example `~/.zshrc` and `~/.config/nvim`.
   If you do not move them, Stow stops and does not link the packages.
5. Link the packages:

   ```zsh
   cd ~/dotfiles && stow zsh nvim aerospace wezterm herdr agents claude
   ```

6. Make the link from Claude Code to the shared skills:

   ```zsh
   mkdir -p ~/.claude/skills && for d in ~/.agents/skills/*; do ln -sfn "../../.agents/skills/$(basename "$d")" ~/.claude/skills/; done
   ```

7. Install the `kun` skill with `npx skills add kunchenguid/kun`.
   This repository does not contain the `kun` skill because its source has no license.
8. Open a new terminal.
9. Start `nvim` one time. LazyVim then installs its plugins.
10. Give AeroSpace the Accessibility permission in System Settings.
    Do this step again after each AeroSpace upgrade.

## Screen recording mode

Daily AeroSpace use stays on the Option shortcuts, tiling layout, gaps, and the 8 px blue focus border.
Recording mode is a separate AeroSpace binding mode for a talking head plus screen share.

Hyper in this repository means Control+Option+Command, with no Shift.
Map one Kinesis Advantage 360 thumb key to hold those three modifiers. The steps are manual and are listed below.

| Shortcut | Action |
| --- | --- |
| Hyper+1 | Open recording workspace `REC1` for code, then enter recording mode. |
| Hyper+2 | Open recording workspace `REC2` for the browser, then enter recording mode. |
| Hyper+3 | Open recording workspace `REC3` for tldraw, then enter recording mode. |
| Hyper+Shift+1, Hyper+Shift+2, Hyper+Shift+3 | Move the focused window to that recording workspace. These bindings work in the daily mode. |
| Hyper+R | Leave recording mode, restore the daily layout and bindings, and restore the focus border. |
| Esc | Leave recording mode. This binding is active only while recording mode is on. |

Each recording workspace uses accordion layout and fullscreens the focused window with outer gaps removed.
JankyBorders hides the focus border while recording mode is active.
Daily Option shortcuts are inactive in recording mode, so a stray Option chord cannot rearrange windows during a take.
While recording mode is active, Esc leaves that mode and does not reach the focused app.

AeroSpace has no command that changes gaps at runtime.
Recording mode therefore uses fullscreen with outer gaps removed, and it leaves the daily gap values unchanged.

WezTerm still uses a transparent background. The desktop can show through the terminal during a recording.

### Map a Kinesis thumb key to Hyper

These steps are manual. This repository does not program the keyboard.

Pick a thumb cluster key that you can spare. On the default layout, End on the left cluster is a reasonable candidate.

#### SmartSet, standard Advantage 360

Use the token `xaws`, which holds Control+Alt+Win and does not hold Shift.
Do not use the `hypr` token. That token also holds Shift.

1. Open the SmartSet App, or mount the keyboard v-Drive and edit the active `layouts/layoutN.txt` file.
2. Assign `xaws` to the chosen thumb key. To keep the original tap action, use tap and hold, for example `[end]>[end][t&h250][xaws]`.
3. Save the layout, then refresh or remount the keyboard so the new map loads.
4. Hold that thumb key and press 1, 2, 3, or R to use the recording shortcuts.

#### ZMK, Advantage 360 Pro

Define Hyper as Command+Option+Control, with no Shift, then bind it to a thumb key.

```c
#define HYP LG(LA(LCTRL))
```

Replace the chosen thumb binding with `&kp HYP` so a hold of that key holds Hyper.
If you still need the original tap action, use a hold tap such as `&mt HYP END`.

If the keyboard is on Clique firmware, assign a hold action of Left Control, Left Option, and Left Command to the same thumb key.
Flash or save the keymap, then hold the thumb key to use the recording shortcuts.

## Private setup

Only my machines use this section.
The `claude` package loads `~/personal/memory/preferences.md`.
This file is in my private memory repository.
On a new machine, set up access to my personal GitHub account and clone the memory repository to `~/personal/memory`.
My private notes contain the steps.

## Files to make by hand

This repository does not contain these files:

- `~/.config/zsh/local.zsh`. This file contains the aliases, logins and secrets for one machine. Git ignores this file.
- `~/.gitconfig` and `~/.config/git/ignore`.
- A Nerd Font for the prompt and file icons. Set the font in the terminal.
- `~/.claude/skills/synced/`. Claude.ai sync controls this folder. Do not add it to this repository.

## Daily tasks

- When you start to use a new tool, add one line for it to the `Brewfile`.
- Before you install an agent skill, decide if all sessions need it or only one project needs it.
  - A global skill loads in all sessions. This includes agent tools that have their own rules for plans, tests and releases. Thus, keep the `agents` package small.
  - Put a skill for only some repositories in the `.claude/skills/` folder of that project. Or, install it as a plugin at project or local scope (`/plugin install`).
  - A skill bundle with fixed rules for plans, tests or releases is a project skill by default.
  - If you are not sure, install the skill at project level first. Move it to this package only when all sessions need it.
- `npx skills add` puts a new global skill in this repository through the symbolic link. Do these steps:
  1. Run `git status`.
  2. Commit the new skill.
  3. Link the skill into Claude Code (step 6 of the setup), or select Claude Code in the installer.
- Run `ls -la ~/.agents`. If `.skill-lock.json` has no arrow, a tool replaced the symbolic link. Do these steps:
  1. Move the file back into `agents/.agents/`.
  2. Run `stow agents` again.
- Commits in this repository use my GitHub noreply email. This email is set in the local configuration of this repository.
- Do not put information about my employer or clients in this repository. This repository is public.
