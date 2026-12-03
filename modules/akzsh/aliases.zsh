# Generic aliases and small utility functions

# Allow aliases to expand after sudo (trailing space enables it)
alias sudo='sudo '

# Pager-aware cat replacement
command -v bat &> /dev/null && alias cat='bat -p'

# Filesystem operation shortcuts
alias rrf='rm -rf'
alias lnk='ln -s'
alias rlnk='ln -snf'

# Print the real path of one or more commands on $PATH. Usage: rp cmd...
function rp() {
  local cmd resolved
  for cmd in "$@"; do
    if ! resolved=$(command -v -- "$cmd" 2>/dev/null); then
      print -u2 -- "rp: command not found: $cmd"
      return 1
    fi
    if [[ -e $resolved ]]; then
      realpath -- "$resolved"
    else
      print -r -- "$resolved"
    fi
  done
}

# Reload the current shell (re-reads config)
function reload() { exec zsh; }

# Print $PATH one entry per line
function path() { print -l ${(s/:/)PATH}; }

# Show listening TCP ports (uses ss if available, else lsof)
function ports() {
  if command -v ss &> /dev/null; then
    ss -tlnp
  elif command -v lsof &> /dev/null; then
    lsof -i -P -n | command grep LISTEN
  fi
}

# Show local IP addresses (LAN), one per line. For public IP: curl ifconfig.me
function localip() {
  local -a ips
  case ${OSTYPE-} in
    darwin*)
      ips=($(ifconfig 2>/dev/null | awk '/inet / && $2 != "127.0.0.1" { print $2 }'))
      ;;
    *)
      if command -v hostname >/dev/null 2>&1 && ips=($(hostname -I 2>/dev/null)); then
        :
      elif command -v ip >/dev/null 2>&1; then
        ips=($(ip -o -4 addr show scope global 2>/dev/null | awk '{ sub(/\/.*/, "", $4); print $4 }'))
      fi
      ;;
  esac
  (( ${#ips} > 0 )) && print -l -- "${ips[@]}"
}
