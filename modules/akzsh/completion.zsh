# Built-in complist module
zmodload -i zsh/complist

# Case-insensitive (all), partial-word, and substring completion
if [[ "${AKZSH_CASE_SENSITIVE:-false}" == true ]]; then
  zstyle ':completion:*' matcher-list '' 'r:|?=**'
else
  zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' '+r:|?=**'
fi

zstyle ':completion:complete:*:options' sort false
zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm -w -w"

# Automatically load bash completion functions
autoload -Uz +X bashcompinit && bashcompinit
