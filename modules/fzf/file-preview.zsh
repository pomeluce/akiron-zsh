#!/usr/bin/env zsh

_akzsh_preview_dir="${0:A:h}"

_akzsh_clear_ueberzugpp() {
  if [[ -n ${UEBERZUG_SOCKET-} && -S ${UEBERZUG_SOCKET} ]] && command -v ueberzugpp >/dev/null 2>&1; then
    ueberzugpp cmd -s "$UEBERZUG_SOCKET" -i preview -a remove >/dev/null 2>&1 || true
  fi
}

_akzsh_file_preview() {
  local target="${1-}"
  if [[ ! -e $target && ! -L $target && $target == '~/'* ]]; then
    target="${HOME}/${target#\~/}"
  fi
  [[ -e $target || -L $target ]] || {
    _akzsh_clear_ueberzugpp
    print -r -- "No preview available"
    return 0
  }

  local mime category
  mime=$(file -bL --mime-type -- "$target" 2>/dev/null)
  category=${mime%%/*}

  [[ $category == image ]] || _akzsh_clear_ueberzugpp

  if [[ -d $target ]]; then
    if command -v eza >/dev/null 2>&1; then
      eza -l --no-user --no-time --icons -- "$target"
    elif command -v lsd >/dev/null 2>&1; then
      lsd -l --icon=always -- "$target"
    else
      case ${OSTYPE-} in
        darwin*|*bsd*) ls -G -- "$target" ;;
        *) ls --color=always -- "$target" ;;
      esac
    fi
  elif [[ $category == text || $mime == application/(json|xml|javascript|x-yaml|toml|x-sh|x-shellscript) ]]; then
    if command -v bat >/dev/null 2>&1; then
      bat --style=plain --color=always -- "$target"
    elif command -v batcat >/dev/null 2>&1; then
      batcat --style=plain --color=always -- "$target"
    else
      cat -- "$target"
    fi 2>/dev/null | head -n 1000
  elif [[ $category == image ]]; then
    zsh "${_akzsh_preview_dir}/img-preview.zsh" "$target"
  else
    print -r -- "$target is a ${category:-unknown} file (${mime:-unknown})"
  fi
}

_akzsh_file_preview "$@"
