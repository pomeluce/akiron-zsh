# Restore last working directory on startup (only when starting in $HOME)
[[ ${AKZSH_IN_LASTDIR:-false} == true ]] || return 0

function _akzsh_chpwd_lastdir() {
  local cache_dir="${AKZSH_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/akzsh}"
  print -r -- "$PWD" >| "${cache_dir}/currentdir"
}

autoload -Uz add-zsh-hook && add-zsh-hook chpwd _akzsh_chpwd_lastdir

() {
  [[ $PWD == $HOME ]] || return 0
  local cache_dir="${AKZSH_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/akzsh}"
  local state_file="${cache_dir}/currentdir"
  local target_dir=""
  [[ -r ${state_file} ]] && IFS= read -r target_dir < "${state_file}"
  if [[ -n ${target_dir} && -d ${target_dir} && ${target_dir} != $PWD ]]; then
    builtin cd -q -- "${target_dir}"
  fi
}
