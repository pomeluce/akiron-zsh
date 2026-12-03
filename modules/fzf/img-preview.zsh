#!/usr/bin/env zsh

_ueb_tmp_dir=""
_ueb_pid=""
_ueb_socket=""

_cleanup_ueberzugpp() {
  if [[ -n $_ueb_socket && -S $_ueb_socket ]]; then
    ueberzugpp cmd -s "$_ueb_socket" -i preview -a remove >/dev/null 2>&1 || true
  fi
  if [[ -n $_ueb_pid ]]; then
    kill "$_ueb_pid" >/dev/null 2>&1 || true
  fi
  if [[ -n $_ueb_tmp_dir && -d $_ueb_tmp_dir ]]; then
    command rm -rf -- "$_ueb_tmp_dir"
  fi
  _ueb_socket=""
  _ueb_pid=""
  _ueb_tmp_dir=""
}

_preview_chafa() {
  local image=$1
  command -v chafa >/dev/null 2>&1 || return 1
  local cols="${FZF_PREVIEW_COLUMNS:-${COLUMNS:-80}}"
  local lines="${FZF_PREVIEW_LINES:-${LINES:-24}}"
  # Force cell-based symbols output and disable /dev/tty probing:
  # direct kitty/sixel placements are not cleared by fzf --height on exit.
  chafa --probe=off -f symbols --animate=off --polite=on -s "${cols}x${lines}" -- "$image" 2>/dev/null ||
    chafa -f symbols -s "${cols}x${lines}" -- "$image"
}

_preview_ueberzugpp() {
  local image=$1
  command -v ueberzugpp >/dev/null 2>&1 || return 1

  local -i x y w h
  x=${FZF_PREVIEW_LEFT:-0}
  y=${FZF_PREVIEW_TOP:-0}
  w=${FZF_PREVIEW_COLUMNS:-$(( ${COLUMNS:-80} / 2 ))}
  h=${FZF_PREVIEW_LINES:-$(( ${LINES:-24} - 2 ))}
  (( x < 0 )) && x=0
  (( y < 0 )) && y=0
  (( w < 1 )) && w=1
  (( h < 1 )) && h=1

  if [[ -n ${UEBERZUG_SOCKET-} && -S ${UEBERZUG_SOCKET} ]]; then
    ueberzugpp cmd -s "$UEBERZUG_SOCKET" -i preview -a add \
      -x "$x" -y "$y" --max-width "$w" --max-height "$h" -f "$image"
    return $?
  fi

  trap _cleanup_ueberzugpp EXIT INT TERM HUP

  _ueb_tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/akzsh-ueberzugpp.XXXXXX") || {
    trap - EXIT INT TERM HUP
    return 1
  }
  local pid_file="${_ueb_tmp_dir}/ueberzugpp.pid"

  ueberzugpp layer --no-stdin --silent --pid-file "$pid_file" &
  _ueb_pid=$!

  zmodload zsh/zselect 2>/dev/null || true
  local -i attempt=0
  local candidate_tmp="${TMPDIR:-/tmp}/ueberzugpp-${_ueb_pid}.socket"
  local candidate_def="/tmp/ueberzugpp-${_ueb_pid}.socket"

  while (( attempt < 20 )); do
    if [[ -S $candidate_tmp ]]; then
      _ueb_socket=$candidate_tmp
      break
    elif [[ -S $candidate_def ]]; then
      _ueb_socket=$candidate_def
      break
    fi
    kill -0 "$_ueb_pid" 2>/dev/null || break
    if (( ${+builtins[zselect]} )); then
      zselect -t 5
    else
      sleep 0.05
    fi
    (( attempt++ ))
  done

  if [[ -z $_ueb_socket || ! -S $_ueb_socket ]]; then
    _cleanup_ueberzugpp
    trap - EXIT INT TERM HUP
    return 1
  fi

  if ! ueberzugpp cmd -s "$_ueb_socket" -i preview -a add \
    -x "$x" -y "$y" --max-width "$w" --max-height "$h" -f "$image"; then
    _cleanup_ueberzugpp
    trap - EXIT INT TERM HUP
    return 1
  fi

  wait "$_ueb_pid" 2>/dev/null || true
}

_preview_fallback() {
  local image=$1
  if command -v img2txt >/dev/null 2>&1; then
    img2txt -- "$image"
  else
    file -b -- "$image"
  fi
}

_akzsh_img_preview() {
  local image="${1-}"
  [[ -f $image && -r $image ]] || {
    print -u2 -- "img-preview: unreadable image file: $image"
    return 1
  }

  local previewer="${AKZSH_IMAGE_PREVIEWER:-auto}"
  case "$previewer" in
    ueberzugpp)
      _preview_ueberzugpp "$image" || _preview_chafa "$image" || _preview_fallback "$image"
      ;;
    chafa|auto|*)
      _preview_chafa "$image" || _preview_ueberzugpp "$image" || _preview_fallback "$image"
      ;;
  esac
}

_akzsh_img_preview "$@"
