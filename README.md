# minimal-prompt

A minimal dark prompt for zsh on Linux.

![minimal-prompt with the default black background](images/black.png)

- Shows your username, hostname and current folder
- The dot is **white** when the last command worked and **red** when it failed
- Command names are coloured as you type, and turn red if the command doesn't exist
- Six built-in backgrounds, or any colour you like

## Install

```bash
git clone https://github.com/YOUR-USERNAME/minimal-prompt.git
cd minimal-prompt
bash setup-terminal.sh && zsh
```

Run it as your normal user, not with `sudo`. If zsh or git is missing, the script installs it with your package manager and may ask for your password.

To use zsh every time you open a terminal, run this once, then log out and back in:

```bash
chsh -s "$(command -v zsh)"
```

## Change the background

```bash
bash setup-terminal.sh --bg navy && zsh
bash setup-terminal.sh --bg '#1a1b26' && zsh
```

Keep the quotes around colour codes. The script remembers your choice the next time you run it.

![All six backgrounds](images/all-backgrounds.png)

| Name | Colour |
|---|---|
| `black` (default) | `#060606` |
| `gray` | `#1e1e1e` |
| `navy` | `#0b1426` |
| `purple` | `#1a1026` |
| `green` | `#0a1a12` |
| `red` | `#1f0c0e` |

## Use your own label

Show a name of your choice instead of `user@hostname`:

```bash
bash setup-terminal.sh --label mybox && zsh
```

Run the script without `--label` to go back to `user@hostname`.

## Change the other colours

Edit the top of `~/.config/minimal-prompt/theme.zsh`, then open a new terminal. Running the script again resets everything there except the background.

| Setting | What it colours |
|---|---|
| `MP_BG` | Background |
| `MP_FG` | Normal text |
| `MP_DIR` | Current folder |
| `MP_OK` | Dot after a command that worked |
| `MP_FAIL` | Dot after a command that failed |
| `MP_BAD` | Commands that don't exist |
| `MP_CMD` | Command names |

## Uninstall

```bash
bash setup-terminal.sh --uninstall
```

Then open a new terminal. zsh and git stay installed. If you made zsh your default shell and want bash back, run `chsh -s /bin/bash`.

## Troubleshooting

**The background doesn't change.** Some terminal apps ignore background colours set by a script. Set the background in the app's own appearance settings instead.

**The prompt looks different from the pictures.** Another prompt theme, such as Starship or Powerlevel10k, may be overriding it. Turn that off and open a new terminal.

## What it changes

- Adds three lines to `~/.zshrc`, after making a backup copy next to it
- Creates `~/.config/minimal-prompt/`

Syntax colouring comes from [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting), which the script downloads from GitHub.
