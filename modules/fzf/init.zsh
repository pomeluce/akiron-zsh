# Only load if fzf is available
command -v fzf >/dev/null 2>&1 || return 0

typeset -g _akzsh_fzf_dir="${0:A:h}"
typeset -g _akzsh_cache_dir="${AKZSH_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/akzsh}"

# If you use a terminal emulator where each box-drawing character takes 2 columns,
# try setting RUNEWIDTH_EASTASIAN to 1. If the border is still not properly rendered, set --no-unicode.
export RUNEWIDTH_EASTASIAN="${RUNEWIDTH_EASTASIAN:-0}"

export FZF_DEFAULT_OPTS="--height 16 --scrollbar=▌▐ --info=inline-right --layout=reverse --history=${_akzsh_cache_dir}/fzfhistory"

if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND="fd --exclude={.git,.idea,.vscode,.sass-cache,node_modules,build,dist,vendor} --type f"
elif command -v fdfind >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND="fdfind --exclude={.git,.idea,.vscode,.sass-cache,node_modules,build,dist,vendor} --type f"
fi

export FZF_PREVIEW_COMMAND="zsh ${(q)_akzsh_fzf_dir}/file-preview.zsh {}"

zstyle ':fzf-tab:complete:_zlua:*' query-string input
zstyle ':completion:*:descriptions' format "[%d]"
zstyle ':fzf-tab:*' group-colors $'\033[15m' $'\033[14m' $'\033[33m' $'\033[35m' $'\033[15m' $'\033[14m' $'\033[33m' $'\033[35m'
zstyle ':fzf-tab:*' prefix ''
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview '[ "$group" = "process ID" ] && ps --pid=$word -o cmd --no-headers -w -w'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-flags --preview-window=down:3:wrap
zstyle ':fzf-tab:complete:systemctl-*:*' fzf-preview 'SYSTEMD_COLORS=1 systemctl status $word'
zstyle ':fzf-tab:complete:yay:*' fzf-preview 'yay -Qi $word || yay -Si $word'
zstyle ':fzf-tab:complete:pacman:*' fzf-preview 'pacman -Qi $word || pacman -Si $word'
zstyle ':fzf-tab:complete:(\\|)run-help:*' fzf-preview 'run-help $word'
zstyle ':fzf-tab:complete:(\\|*/|)man:*' fzf-preview 'man $word'
zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview 'git diff --color=always $word'
zstyle ':fzf-tab:complete:git-log:*' fzf-preview 'git log --color=always $word'
zstyle ':fzf-tab:complete:git-show:*' fzf-preview 'git show --color=always $word'
zstyle ':fzf-tab:complete:git-checkout:*' fzf-preview '[ -f "$realpath" ] && git diff --color=always $word || git log --color=always $word'
zstyle ':fzf-tab:complete:*:*' fzf-preview "zsh ${(q)_akzsh_fzf_dir}/file-preview.zsh \${(Q)realpath}"
zstyle ':fzf-tab:complete:*:*' fzf-flags --height=16

# Bind Ctrl+R to fzf-powered history search when enabled
if zmodload -e zsh/zle 2>/dev/null && [[ ${AKZSH_HISTORY_SHOW:-true} != false ]]; then
  function _akzsh_fzf_history_widget() {
    local selected
    selected=$(fc -rln 1 | awk '!seen[$0]++' | fzf --query="$LBUFFER")
    if (( $? == 0 )) && [[ -n $selected ]]; then
      BUFFER="$selected"
      CURSOR=$#BUFFER
    fi
    zle redisplay
  }
  zle -N _akzsh_fzf_history_widget
  bindkey '^r' _akzsh_fzf_history_widget
fi

unset _akzsh_fzf_dir _akzsh_cache_dir
