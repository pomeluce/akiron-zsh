# vim:et sts=2 sw=2 ft=zsh

typeset -g _akzsh_prompt_line1=""
typeset -g _akzsh_prompt_vimode='%(!.#.)'

_prompt_asciiship_keymap_select() {
  case ${KEYMAP-} in
    vicmd) _akzsh_prompt_vimode='%S%(!.#.)%s' ;;
    *) _akzsh_prompt_vimode='%(!.#.)' ;;
  esac
  zle reset-prompt
  zle -R
}

if zmodload -e zsh/zle 2>/dev/null; then
  if autoload -Uz is-at-least && is-at-least 5.3; then
    autoload -Uz add-zle-hook-widget && \
      add-zle-hook-widget -Uz keymap-select _prompt_asciiship_keymap_select
  else
    zle -N zle-keymap-select _prompt_asciiship_keymap_select
  fi
fi

typeset -gx VIRTUAL_ENV_DISABLE_PROMPT=1

setopt nopromptbang prompt{cr,percent,sp,subst}

autoload -Uz add-zsh-hook
zmodload zsh/terminfo 2>/dev/null || true
typeset -gA terminfo

# Use 256-color palette if available.
if [[ "${terminfo[colors]:-0}" -ge 256 ]]; then
  _akzsh_prompt_dark="%F{0}"
  _akzsh_prompt_turquoise="%F{73}"
  _akzsh_prompt_orange="%F{179}"
  _akzsh_prompt_red="%F{167}"
  _akzsh_prompt_limegreen="%F{107}"
  _akzsh_prompt_bg_limegreen="%K{107}"
  _akzsh_prompt_bg_orange="%K{179}"
  _akzsh_prompt_bg_red="%K{167}"
  _akzsh_prompt_bg_subtle="%K{236}"
  _akzsh_prompt_bg_turquoise="%K{73}"
  _akzsh_prompt_subtle="%F{236}"
  _akzsh_prompt_magenta="%F{177}"
else
  _akzsh_prompt_dark="%F{black}"
  _akzsh_prompt_turquoise="%F{cyan}"
  _akzsh_prompt_orange="%F{yellow}"
  _akzsh_prompt_red="%F{red}"
  _akzsh_prompt_limegreen="%F{green}"
  _akzsh_prompt_bg_limegreen="%K{green}"
  _akzsh_prompt_bg_orange="%K{yellow}"
  _akzsh_prompt_bg_red="%K{red}"
  _akzsh_prompt_bg_subtle="%K{black}"
  _akzsh_prompt_bg_turquoise="%K{cyan}"
  _akzsh_prompt_subtle="%F{black}"
  _akzsh_prompt_magenta="%F{magenta}"
fi
_akzsh_prompt_reset_color="%f"
_akzsh_prompt_reset_bg="%k"

# Depends on git-info module to show git information.
typeset -gA git_info

if (( ${+functions[git-info]} )); then
  zstyle ':zim:git-info' verbose yes
  zstyle ':zim:git-info:commit' format "HEAD ${_akzsh_prompt_limegreen}(%c)${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:action' format "(${_akzsh_prompt_magenta}%s${_akzsh_prompt_reset_color})"
  zstyle ':zim:git-info:unmerged' format " ${_akzsh_prompt_red}conflict${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:stashed' format " ${_akzsh_prompt_limegreen}${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:unindexed' format " ${_akzsh_prompt_orange}!${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:untracked' format " ${_akzsh_prompt_red}?${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:indexed' format " ${_akzsh_prompt_limegreen}↑${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:ahead' format " ${_akzsh_prompt_magenta}>${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:behind' format " ${_akzsh_prompt_turquoise}<${_akzsh_prompt_reset_color}"
  zstyle ':zim:git-info:keys' format \
    'commit' '%c' \
    'action' '%s' \
    'status' '%U%S%I%u%i%A%B'
fi

_prompt_asciiship_precmd() {
  local style=${AKZSH_PROMPT_STYLE:-compact}
  local user_host="" path_seg="" git_seg="" env_seg=""
  local git_body="" git_ref=""
  local venv_name conda_name

  _akzsh_prompt_vimode='%(!.#.)'

  if (( ${+functions[git-info]} )) && git-info; then
    if [[ -n ${__GIT_INFO_BRANCH-} ]]; then
      git_ref="${_akzsh_prompt_turquoise} ${__GIT_INFO_BRANCH//\%/%%}${_akzsh_prompt_reset_color}"
    elif [[ -n ${git_info[commit]-} ]]; then
      git_ref="${_akzsh_prompt_turquoise} ${git_info[commit]}${_akzsh_prompt_reset_color}"
    fi
    if [[ -n ${git_ref} || -n ${git_info[action]-} || -n ${git_info[status]-} ]]; then
      git_body="${git_ref}${git_info[action]-}${git_info[status]-}"
    fi
  fi

  case ${style} in
    segments)
      if (( EUID == 0 )); then
        user_host="${_akzsh_prompt_red}${_akzsh_prompt_bg_red}${_akzsh_prompt_dark}%B %n %b${_akzsh_prompt_reset_bg}${_akzsh_prompt_reset_color}${_akzsh_prompt_red}${_akzsh_prompt_reset_color} "
      elif [[ -n ${SSH_TTY-} ]]; then
        local username=${USER:-$USERNAME}
        local -u initial=${username:0:1}
        user_host="${_akzsh_prompt_turquoise}${_akzsh_prompt_bg_turquoise}${_akzsh_prompt_dark} ${initial}${username:1} ${_akzsh_prompt_reset_bg}${_akzsh_prompt_reset_color}${_akzsh_prompt_turquoise}${_akzsh_prompt_reset_color} "
      fi

      path_seg="${_akzsh_prompt_limegreen}${_akzsh_prompt_bg_limegreen}${_akzsh_prompt_dark}  %~ ${_akzsh_prompt_reset_bg}${_akzsh_prompt_reset_color}${_akzsh_prompt_limegreen}${_akzsh_prompt_reset_color} "

      if [[ -n ${git_body} ]]; then
        git_seg="${_akzsh_prompt_subtle}${_akzsh_prompt_bg_subtle} ${git_body} ${_akzsh_prompt_reset_bg}${_akzsh_prompt_subtle}${_akzsh_prompt_reset_color} "
      fi

      if [[ -n ${VIRTUAL_ENV-} ]]; then
        venv_name=${VIRTUAL_ENV:t}
        env_seg+="${_akzsh_prompt_orange}${_akzsh_prompt_bg_orange}${_akzsh_prompt_dark}  ${venv_name//\%/%%} ${_akzsh_prompt_reset_bg}${_akzsh_prompt_reset_color}${_akzsh_prompt_orange}${_akzsh_prompt_reset_color} "
      fi
      if [[ -n ${CONDA_DEFAULT_ENV-} ]]; then
        conda_name=${CONDA_DEFAULT_ENV:t}
        env_seg+="${_akzsh_prompt_orange}${_akzsh_prompt_bg_orange}${_akzsh_prompt_dark}  ${conda_name//\%/%%} ${_akzsh_prompt_reset_bg}${_akzsh_prompt_reset_color}${_akzsh_prompt_orange}${_akzsh_prompt_reset_color} "
      fi
      ;;
    compact|*)
      if (( EUID == 0 )); then
        user_host="%B${_akzsh_prompt_red}%n${_akzsh_prompt_reset_color}%b in "
      elif [[ -n ${SSH_TTY-} ]]; then
        local username=${USER:-$USERNAME}
        local -u initial=${username:0:1}
        user_host="${_akzsh_prompt_limegreen}${initial}${username:1}${_akzsh_prompt_reset_color} at ${_akzsh_prompt_limegreen}%m${_akzsh_prompt_reset_color} in "
      fi

      path_seg="${_akzsh_prompt_limegreen} %~${_akzsh_prompt_reset_color}"

      if [[ -n ${git_body} ]]; then
        git_seg=" on ${git_body}"
      fi

      if [[ -n ${VIRTUAL_ENV-} ]]; then
        venv_name=${VIRTUAL_ENV:t}
        env_seg+=" via ${_akzsh_prompt_orange}${venv_name//\%/%%}${_akzsh_prompt_reset_color}"
      fi
      if [[ -n ${CONDA_DEFAULT_ENV-} ]]; then
        conda_name=${CONDA_DEFAULT_ENV:t}
        env_seg+=" via ${_akzsh_prompt_orange}${conda_name//\%/%%}${_akzsh_prompt_reset_color}"
      fi
      ;;
  esac

  _akzsh_prompt_line1="${user_host}${path_seg}${git_seg}${env_seg}"
}

add-zsh-hook precmd _prompt_asciiship_precmd

PS1=$'\n${_akzsh_prompt_line1}\n%(?.'${_akzsh_prompt_limegreen}'.'${_akzsh_prompt_red}')${_akzsh_prompt_vimode}'${_akzsh_prompt_reset_color}' '

unset RPS1
