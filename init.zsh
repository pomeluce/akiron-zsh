export AKZSH_HOME="${0:A:h}"
export AKZSH_CACHE="${AKZSH_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/akzsh}"

if [[ -z ${AKZSH_GREP_EXCLUDE_FOLDERS-} ]]; then
  export AKZSH_GREP_EXCLUDE_FOLDERS='{.bzr,CVS,.git,.hg,.svn,.idea,.tox}'
else
  export AKZSH_GREP_EXCLUDE_FOLDERS
fi
export AKZSH_CASE_SENSITIVE="${AKZSH_CASE_SENSITIVE:-false}"
export AKZSH_IN_LASTDIR="${AKZSH_IN_LASTDIR:-false}"
export AKZSH_HISTORY_SHOW="${AKZSH_HISTORY_SHOW:-true}"
export AKZSH_PROMPT_STYLE="${AKZSH_PROMPT_STYLE:-compact}"
export AKZSH_IMAGE_PREVIEWER="${AKZSH_IMAGE_PREVIEWER:-auto}"
export AKZSH_EXTRA_ZIMRC="${AKZSH_EXTRA_ZIMRC:-}"
export AKZSH_LOCAL_CONFIG="${AKZSH_LOCAL_CONFIG:-}"

export ZIM_CONFIG_FILE="$AKZSH_HOME/zimrc"
export ZIM_HOME="${AKZSH_ZIM_HOME:-${ZIM_HOME:-$AKZSH_CACHE/zim}}"

if [[ ! -d $AKZSH_CACHE ]]; then
  mkdir -p "$AKZSH_CACHE"
fi

zstyle ':zim:completion' dumpfile "$AKZSH_CACHE/zcompdump"

# Download zimfw plugin manager if missing.
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  curl -fsSL --connect-timeout 10 --create-dirs -o "${ZIM_HOME}/zimfw.zsh" \
    https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh || {
      print -u2 "akzsh: failed to download zimfw.zsh"
      return 1
    }
fi

# Rebuild zim init.zsh when store path, zimrc, or extra zimrc changes.
() {
  local stamp_file="${ZIM_HOME}/.akzsh-stamp"
  local extra_zimrc=""
  if [[ -n ${AKZSH_EXTRA_ZIMRC-} && -r ${AKZSH_EXTRA_ZIMRC} ]]; then
    extra_zimrc="${AKZSH_EXTRA_ZIMRC}"
  elif [[ -r ${XDG_CONFIG_HOME:-$HOME/.config}/akzsh/zimrc.local ]]; then
    extra_zimrc="${XDG_CONFIG_HOME:-$HOME/.config}/akzsh/zimrc.local"
  fi

  local -A st
  local zimrc_real="${ZIM_CONFIG_FILE:A}"
  local zimrc_meta="0:0" extra_meta=""
  if zmodload -F zsh/stat b:zstat 2>/dev/null; then
    zstat -H st -- "${zimrc_real}" 2>/dev/null && zimrc_meta="${st[mtime]}:${st[size]}"
    if [[ -n ${extra_zimrc} ]]; then
      st=()
      zstat -H st -- "${extra_zimrc:A}" 2>/dev/null && extra_meta="${extra_zimrc:A}:${st[mtime]}:${st[size]}"
    fi
  else
    [[ -n ${extra_zimrc} ]] && extra_meta="${extra_zimrc:A}"
  fi

  local fingerprint="${AKZSH_HOME:A}|${zimrc_real}:${zimrc_meta}|${extra_meta}"
  local current_stamp=""
  [[ -r ${stamp_file} ]] && IFS= read -r current_stamp < "${stamp_file}"

  if [[ ! -f ${ZIM_HOME}/init.zsh || ${fingerprint} != ${current_stamp} ]]; then
    if [[ -r ${ZIM_HOME}/zimfw.zsh ]]; then
      source "${ZIM_HOME}/zimfw.zsh" init -q && {
        [[ -d ${ZIM_HOME} ]] || mkdir -p "${ZIM_HOME}"
        print -r -- "${fingerprint}" >| "${stamp_file}"
      }
    fi
  fi
}

# Initialize LS_COLORS before zimfw/completion reads it for list-colors.
if [[ -z ${LS_COLORS-} ]] && (( ${+commands[dircolors]} )); then
  eval "$(dircolors -b)"
fi

# Clear pre-initialized completion state (from system /etc/zshrc or prior
# reloads) so zimfw's completion module can initialize cleanly without warnings.
if [[ ${TERM-} != dumb ]]; then
  (( ${+_comps} )) && unset _comps
  (( ${+functions[compinit]} )) && unfunction compinit
fi

# Initialize modules.
if [[ -f ${ZIM_HOME}/init.zsh ]]; then
  source "${ZIM_HOME}/init.zsh"
fi

# Load optional local user configuration.
if [[ -n ${AKZSH_LOCAL_CONFIG-} && -r ${AKZSH_LOCAL_CONFIG} ]]; then
  source "${AKZSH_LOCAL_CONFIG}"
elif [[ -r ${XDG_CONFIG_HOME:-$HOME/.config}/akzsh/local.zsh ]]; then
  source "${XDG_CONFIG_HOME:-$HOME/.config}/akzsh/local.zsh"
fi
