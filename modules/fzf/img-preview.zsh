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

# Official Kitty row/column diacritics (rowcolumn-diacritics.txt, 297 entries)
typeset -ga _akzsh_kitty_diacritics=(
  0305 030D 030E 0310 0312 033D 033E 033F 0346 034A 034B 034C 0350 0351 0352 0357
  035B 0363 0364 0365 0366 0367 0368 0369 036A 036B 036C 036D 036E 036F 0483 0484
  0485 0486 0487 0592 0593 0594 0595 0597 0598 0599 059C 059D 059E 059F 05A0 05A1
  05A8 05A9 05AB 05AC 05AF 05C4 0610 0611 0612 0613 0614 0615 0616 0617 0657 0658
  0659 065A 065B 065D 065E 06D6 06D7 06D8 06D9 06DA 06DB 06DC 06DF 06E0 06E1 06E2
  06E4 06E7 06E8 06EB 06EC 0730 0732 0733 0735 0736 073A 073D 073F 0740 0741 0743
  0745 0747 0749 074A 07EB 07EC 07ED 07EE 07EF 07F0 07F1 07F3 0816 0817 0818 0819
  081B 081C 081D 081E 081F 0820 0821 0822 0823 0825 0826 0827 0829 082A 082B 082C
  082D 0951 0953 0954 0F82 0F83 0F86 0F87 135D 135E 135F 17DD 193A 1A17 1A75 1A76
  1A77 1A78 1A79 1A7A 1A7B 1A7C 1B6B 1B6D 1B6E 1B6F 1B70 1B71 1B72 1B73 1CD0 1CD1
  1CD2 1CDA 1CDB 1CE0 1DC0 1DC1 1DC3 1DC4 1DC5 1DC6 1DC7 1DC8 1DC9 1DCB 1DCC 1DD1
  1DD2 1DD3 1DD4 1DD5 1DD6 1DD7 1DD8 1DD9 1DDA 1DDB 1DDC 1DDD 1DDE 1DDF 1DE0 1DE1
  1DE2 1DE3 1DE4 1DE5 1DE6 1DFE 20D0 20D1 20D4 20D5 20D6 20D7 20DB 20DC 20E1 20E7
  20E9 20F0 2CEF 2CF0 2CF1 2DE0 2DE1 2DE2 2DE3 2DE4 2DE5 2DE6 2DE7 2DE8 2DE9 2DEA
  2DEB 2DEC 2DED 2DEE 2DEF 2DF0 2DF1 2DF2 2DF3 2DF4 2DF5 2DF6 2DF7 2DF8 2DF9 2DFA
  2DFB 2DFC 2DFD 2DFE 2DFF A66F A67C A67D A6F0 A6F1 A8E0 A8E1 A8E2 A8E3 A8E4 A8E5
  A8E6 A8E7 A8E8 A8E9 A8EA A8EB A8EC A8ED A8EE A8EF A8F0 A8F1 AAB0 AAB2 AAB3 AAB7
  AAB8 AABE AABF AAC1 FE20 FE21 FE22 FE23 FE24 FE25 FE26 10A0F 10A38 1D185 1D186
  1D187 1D188 1D189 1D1AA 1D1AB 1D1AC 1D1AD 1D242 1D243 1D244
)

# Encode hex codepoint ($1) to raw UTF-8 bytes in REPLY without external forks or UTF-8 locale dependency.
_akzsh_utf8_cp() {
  local -i cp=$(( 16#$1 ))
  local h1 h2 h3 h4
  if (( cp < 0x800 )); then
    printf -v h1 "%02x" $(( 0xC0 | (cp >> 6) ))
    printf -v h2 "%02x" $(( 0x80 | (cp & 0x3F) ))
    printf -v REPLY "\\x${h1}\\x${h2}"
  elif (( cp < 0x10000 )); then
    printf -v h1 "%02x" $(( 0xE0 | (cp >> 12) ))
    printf -v h2 "%02x" $(( 0x80 | ((cp >> 6) & 0x3F) ))
    printf -v h3 "%02x" $(( 0x80 | (cp & 0x3F) ))
    printf -v REPLY "\\x${h1}\\x${h2}\\x${h3}"
  else
    printf -v h1 "%02x" $(( 0xF0 | (cp >> 18) ))
    printf -v h2 "%02x" $(( 0x80 | ((cp >> 12) & 0x3F) ))
    printf -v h3 "%02x" $(( 0x80 | ((cp >> 6) & 0x3F) ))
    printf -v h4 "%02x" $(( 0x80 | (cp & 0x3F) ))
    printf -v REPLY "\\x${h1}\\x${h2}\\x${h3}\\x${h4}"
  fi
}

_detect_chafa_protocol() {
  case ${AKZSH_IMAGE_PROTOCOL:-auto} in
    kitty)       REPLY=kitty; return 0 ;;
    iterm|iterm2) REPLY=iterm; return 0 ;;
    sixel|sixels) REPLY=sixels; return 0 ;;
    symbols)     REPLY=symbols; return 0 ;;
    auto|'')     ;;
  esac

  # Nested virtual terminals and multiplexers absorb pixel protocols or lack passthrough
  if [[ ${TERM-} == dumb || -n ${NVIM-} || -n ${NVIM_LISTEN_ADDRESS-} || -n ${VIM_TERMINAL-} || -n ${INSIDE_EMACS-} || -n ${TMUX-} || -n ${STY-} || -n ${ZELLIJ-} || -n ${ZELLIJ_SESSION_NAME-} || -n ${ZED_TERM-} ]]; then
    REPLY=symbols
    return 0
  fi

  case ${TERM-} in
    xterm-kitty|xterm-ghostty|kitty)
      REPLY=kitty
      return 0
      ;;
    wezterm|rio|rio-*)
      REPLY=iterm
      return 0
      ;;
    foot|foot-*|contour|contour-*|konsole|konsole-*|mlterm|mlterm-*|darktile|darktile-*|yaft|yaft-*|*-sixel)
      REPLY=sixels
      return 0
      ;;
    alacritty|alacritty-*|st|st-*|rxvt*|urxvt*|linux|vt[0-9]*)
      REPLY=symbols
      return 0
      ;;
  esac

  if [[ -n ${TERM_PROGRAM-} ]]; then
    case ${TERM_PROGRAM} in
      ghostty|kitty)
        REPLY=kitty
        ;;
      WezTerm|iTerm.app|rio|mintty|Tabby|Bobcat)
        REPLY=iterm
        ;;
      contour|BlackBox|foot|mlterm)
        REPLY=sixels
        ;;
      *)
        REPLY=symbols
        ;;
    esac
    return 0
  fi

  if [[ -n ${KITTY_WINDOW_ID-} || -n ${GHOSTTY_RESOURCES_DIR-} ]]; then
    REPLY=kitty
  elif [[ -n ${WEZTERM_PANE-} || -n ${WEZTERM_EXECUTABLE-} || -n ${ITERM_SESSION_ID-} || -n ${MINTTY_SHORTCUT-} ]]; then
    REPLY=iterm
  elif [[ -n ${KONSOLE_VERSION-} || -n ${KONSOLE_DBUS_SESSION-} ]]; then
    REPLY=sixels
  else
    REPLY=symbols
  fi
}

# Transmit Kitty graphics with virtual placement (U=1) bound to U+10EEEE cells so fzf --height clears them via CSI J.
_preview_chafa_kitty() {
  local image=$1 cols=$2 lines=$3
  local raw
  raw=$(chafa --probe=off -f kitty --animate=off --polite=on -s "${cols}x${lines}" -- "$image" 2>/dev/null ||
    chafa -f kitty --animate=off -s "${cols}x${lines}" -- "$image" 2>/dev/null) || return 1
  raw=${raw%$'\n'}
  [[ $raw == $'\e_Ga=T,'* ]] || return 1

  local header="${raw%%$'\e\\'*}"
  local -i c=0 r=0
  local tmp
  if [[ $header == *,c=* ]]; then
    tmp=${header#*,c=}
    c=${tmp%%[,;]*}
  fi
  if [[ $header == *,r=* ]]; then
    tmp=${header#*,r=}
    r=${tmp%%[,;]*}
  fi
  (( c > 0 && r > 0 && r <= ${#_akzsh_kitty_diacritics} )) || return 1

  # Fixed preview image ID 674650 (0x0A4B5A) lets us replace previous preview data via d=I without affecting other images.
  local prefix=$'\e_Ga=T,'
  local repl=$'\e_Ga=d,d=I,i=674650,q=2\e\\\e_Ga=T,U=1,i=674650,'
  print -rn -- "${repl}${raw#$prefix}"

  local ph=$'\xf4\x8e\xbb\xae'
  local col0=$'\xcc\x85'
  local tail=""
  local -i j row
  for (( j = 1; j < c; j++ )); do
    tail+=$ph
  done

  for (( row = 0; row < r; row++ )); do
    (( row > 0 )) && print -rn -- $'\n'
    _akzsh_utf8_cp "${_akzsh_kitty_diacritics[row+1]}"
    print -rn -- $'\e[38;2;10;75;90m'"${ph}${REPLY}${col0}${tail}"$'\e[39m'
  done
}

_preview_chafa_iterm() {
  local image=$1 cols=$2 lines=$3
  chafa --probe=off -f iterm --animate=off --polite=on -s "${cols}x${lines}" -- "$image" 2>/dev/null ||
    chafa -f iterm --animate=off -s "${cols}x${lines}" -- "$image" 2>/dev/null
}

_preview_chafa_sixels() {
  local image=$1 cols=$2 lines=$3
  chafa --probe=off -f sixels --animate=off --polite=on -s "${cols}x${lines}" -- "$image" 2>/dev/null ||
    chafa -f sixels --animate=off -s "${cols}x${lines}" -- "$image" 2>/dev/null
}

_preview_chafa_symbols() {
  local image=$1 cols=$2 lines=$3
  # Force cell-based symbols output and disable /dev/tty probing:
  # direct kitty placements are not cleared by fzf --height on exit.
  chafa --probe=off -f symbols --animate=off --polite=on -s "${cols}x${lines}" -- "$image" 2>/dev/null ||
    chafa -f symbols -s "${cols}x${lines}" -- "$image"
}

_preview_chafa() {
  local image=$1
  command -v chafa >/dev/null 2>&1 || return 1
  local cols="${FZF_PREVIEW_COLUMNS:-${COLUMNS:-80}}"
  local lines="${FZF_PREVIEW_LINES:-${LINES:-24}}"
  local REPLY=""
  _detect_chafa_protocol
  case "$REPLY" in
    kitty)  _preview_chafa_kitty "$image" "$cols" "$lines" && return 0 ;;
    iterm)  _preview_chafa_iterm "$image" "$cols" "$lines" && return 0 ;;
    sixels) _preview_chafa_sixels "$image" "$cols" "$lines" && return 0 ;;
  esac
  _preview_chafa_symbols "$image" "$cols" "$lines"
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
