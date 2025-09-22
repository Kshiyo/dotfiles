#
#~/.bashrc
#

[[ $- != *i* ]] && return
alias ls='ls --color=auto'
alias grep='grep --color=auto'
#alias htop='set_title_and_run htop htop'
#alias nmtui='set_title_and_run nmtui nmtui'
#alias vim='set_title_and_run vim vim'
#alias nano='set_title_and_run nano nano'
#alias waybar='set_title_and_run waybar waybar'
alias boombaby='sudo nixos-rebuild switch'
alias byebaby='sudo nix-collect-garbage -d'
alias wall?='swww query'
alias gammaji='busctl --user set-property rs.wl-gammarelay / rs.wl.gammarelay Gamma d'
alias  nixu='nix-shell -p'
alias wlogout='wlogout -l .config/wlogout/layout_1 -C .config/wlogout/style_1.css -b 6 -T 400 -B 400 -L 400 -R 400 &'

PS1='[\u@\h \W]\$'


# Set terminal title to "user@host: cwd"
#case "$TERM" in
#  xterm*|rxvt*|kitty)
#    PROMPT_COMMAND='
#  case "$PWD/" in
#    "$HOME/"*) title="~${PWD#$HOME}";;
#    *)         title="$PWD";;
#  esac
#  echo -ne "\033]0;$title\007"
#'
#    ;;
#esac

#function set_title_and_run() {
#  local name="$1"
#  shift
#  echo -ne "\033]0;$name\007"
#  "$@"
#  # Reset back to prompt title after program exits
#  case "$PWD/" in
#    "$HOME/"*) title="~${PWD#$HOME}";;
#    *)         title="$PWD";;
#  esac
#  echo -ne "\033]0;$title\007"
#}


#starship initiation
eval "$(starship init bash)"
