#!/usr/bin/env bash
# Minimal dark terminal look for zsh:   user@hostname ~/folder ● command args
#   dot is white when the last command worked, red when it failed
#   command names are coloured as you type
#
# Install:     bash setup-terminal.sh
# Background:  bash setup-terminal.sh --bg navy
#              (black, gray, navy, purple, green, red, or a code like '#1a1b26')
# Own label:   bash setup-terminal.sh --label mybox     (instead of user@hostname)
# Uninstall:   bash setup-terminal.sh --uninstall
set -euo pipefail

DIR="$HOME/.config/minimal-prompt"
RC="${ZDOTDIR:-$HOME}/.zshrc"
START="# >>> minimal-prompt >>>"
END="# <<< minimal-prompt <<<"

remove_block() {
  [ -f "$RC" ] || return 0
  local tmp; tmp="$(mktemp)"
  awk -v s="$START" -v e="$END" '$0==s{skip=1} !skip{print} $0==e{skip=0}' "$RC" > "$tmp"
  cat "$tmp" > "$RC"      # keeps permissions and symlinks intact
  rm -f "$tmp"
}

if [ "${1:-}" = "--uninstall" ]; then
  remove_block
  rm -rf "$DIR"
  echo "Removed. Open a new terminal to see your old prompt."
  exit 0
fi

LABEL='%n@%m'     # zsh fills in username and hostname
BG=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --bg|--label) [ "$#" -ge 2 ] || { echo "$1 needs a value" >&2; exit 1; } ;;
  esac
  case "$1" in
    --bg) BG="$2"; shift 2 ;;
    --label)
      LABEL="$2"; shift 2
      case "$LABEL" in
        ""|*[!A-Za-z0-9._@-]*) echo "Label can only use letters, digits and . _ @ -" >&2; exit 1 ;;
      esac ;;
    *) echo "Unknown option: $1 (use --bg, --label or --uninstall)" >&2; exit 1 ;;
  esac
done

# No --bg given: keep the colour from an earlier install
if [ -z "$BG" ] && [ -f "$DIR/theme.zsh" ]; then
  BG="$(sed -n "s/^MP_BG='\(#[0-9A-Fa-f]*\)'.*/\1/p" "$DIR/theme.zsh")"
  [ "$BG" != '#0a0a0a' ] || BG=""     # old default, now matched to the screenshot
fi
case "${BG:-black}" in
  black)     BG='#060606' ;;
  gray|grey) BG='#1e1e1e' ;;
  navy)      BG='#0b1426' ;;
  purple)    BG='#1a1026' ;;
  green)     BG='#0a1a12' ;;
  red)       BG='#1f0c0e' ;;
esac
if ! printf '%s\n' "$BG" | grep -Eq '^#[0-9A-Fa-f]{6}$'; then
  echo "Unknown colour: $BG (use black, gray, navy, purple, green, red or '#rrggbb')" >&2; exit 1
fi

# --- requirements -----------------------------------------------------------
missing=()
command -v zsh >/dev/null || missing+=(zsh)
command -v git >/dev/null || missing+=(git)
if [ "${#missing[@]}" -gt 0 ]; then
  echo "Installing: ${missing[*]}"
  SUDO=""; [ "$(id -u)" -eq 0 ] || SUDO="sudo"
  if   command -v apt-get >/dev/null; then $SUDO apt-get update && $SUDO apt-get install -y "${missing[@]}"
  elif command -v dnf     >/dev/null; then $SUDO dnf install -y "${missing[@]}"
  elif command -v pacman  >/dev/null; then $SUDO pacman -S --needed --noconfirm "${missing[@]}"
  elif command -v zypper  >/dev/null; then $SUDO zypper install -y "${missing[@]}"
  elif command -v apk     >/dev/null; then $SUDO apk add "${missing[@]}"
  elif command -v brew    >/dev/null; then brew install "${missing[@]}"
  else echo "Please install ${missing[*]} yourself, then run this again." >&2; exit 1
  fi
fi

mkdir -p "$DIR"
if [ ! -f "$DIR/highlight/zsh-syntax-highlighting.zsh" ]; then
  rm -rf "$DIR/highlight"
  git clone --quiet --depth 1 \
    https://github.com/zsh-users/zsh-syntax-highlighting.git "$DIR/highlight"
fi

# --- theme ------------------------------------------------------------------
{
  echo "# Edit these to taste, then open a new terminal"
  echo "MP_LABEL='$LABEL'     # %n = username, %m = hostname"
  echo "MP_BG='$BG'        # background"
  cat <<'THEME'
MP_FG='#d8d8d8'        # normal text
MP_DIR='#8a8a8a'       # current folder
MP_OK='#ffffff'        # dot: last command worked
MP_FAIL='#8a2b3c'      # dot: last command failed
MP_BAD='#c4455a'       # command that doesn't exist
MP_CMD='#a8ad55'       # command names

# Use the closest available colour on terminals without 24-bit colour
[[ $COLORTERM == (truecolor|24bit) ]] || zmodload zsh/nearcolor 2>/dev/null

# Window background, text and cursor colour (skipped on the bare Linux console)
if [[ -t 1 && $TERM != (linux|dumb) ]]; then
  printf '\e]10;%s\a\e]11;%s\a\e]12;%s\a' "$MP_FG" "$MP_BG" "$MP_FG"
fi

PROMPT="%F{$MP_FG}${MP_LABEL}%f %F{$MP_DIR}%~%f %(?.%F{$MP_OK}.%F{$MP_FAIL})●%f "
RPROMPT=''

# Syntax highlighting (must load last)
zmodload zsh/zle   # the highlighter silently disables itself without this
[[ -n $ZSH_HIGHLIGHT_VERSION ]] || source "${${(%):-%x}:A:h}/highlight/zsh-syntax-highlighting.zsh"
typeset -gA ZSH_HIGHLIGHT_STYLES
for _mp in command builtin alias function hashed-command precommand reserved-word suffix-alias global-alias arg0; do
  ZSH_HIGHLIGHT_STYLES[$_mp]="fg=$MP_CMD"
done
ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=$MP_BAD"
for _mp in path path_prefix globbing single-hyphen-option double-hyphen-option \
           single-quoted-argument double-quoted-argument commandseparator redirection; do
  ZSH_HIGHLIGHT_STYLES[$_mp]='none'
done
unset _mp
THEME
} > "$DIR/theme.zsh"

# --- hook into .zshrc -------------------------------------------------------
if [ -f "$RC" ] && ! grep -qxF "$START" "$RC"; then
  cp "$RC" "$RC.backup-$(date +%Y%m%d-%H%M%S)"
fi
remove_block
{
  echo "$START"
  echo 'source "$HOME/.config/minimal-prompt/theme.zsh"'
  echo "$END"
} >> "$RC"

echo
echo "Done. Try it now:             zsh"
echo "Make zsh your default shell:  chsh -s $(command -v zsh)   (then log out and in)"
echo "Change colours or label:      $DIR/theme.zsh"