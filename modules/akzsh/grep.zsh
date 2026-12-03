# Configure grep color and excluded directories without leaking variables
() {
  local default_exc='{.bzr,CVS,.git,.hg,.svn,.idea,.tox}'
  local exc_folders="${AKZSH_GREP_EXCLUDE_FOLDERS:-$default_exc}"
  local grep_opts=""

  case ${OSTYPE-} in
    linux*|darwin*)
      grep_opts="--color=auto --exclude-dir=$exc_folders"
      ;;
    *)
      if command grep --color=auto --exclude-dir=.cvs "" &>/dev/null <<< ""; then
        grep_opts="--color=auto --exclude-dir=$exc_folders"
      elif command grep --color=auto --exclude=.cvs "" &>/dev/null <<< ""; then
        grep_opts="--color=auto --exclude=$exc_folders"
      fi
      ;;
  esac

  if [[ -n $grep_opts ]]; then
    alias grep="grep $grep_opts"
    alias egrep="grep -E $grep_opts"
    alias fgrep="grep -F $grep_opts"
  fi
}
