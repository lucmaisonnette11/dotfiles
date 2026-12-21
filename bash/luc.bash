# dotfiles - bash

[[ $- == *i* ]] || return

# historique long et horode
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth
HISTTIMEFORMAT='%d/%m %H:%M  '
shopt -s histappend

if command -v dircolors >/dev/null; then eval "$(dircolors -b)"; fi
alias ls='ls --color=auto'
alias ll='ls -lh'
alias la='ls -lAh'
alias grep='grep --color=auto'
alias ip='ip -color=auto'
alias diff='diff --color=auto'
alias less='less -R'
alias dc='docker compose'
alias cls='clear'

# bat : cat avec coloration syntaxique (Debian l'installe sous le nom batcat)
_bat=$(command -v bat || command -v batcat)
if [[ -n $_bat && $_bat == */batcat ]]; then alias bat='batcat'; fi

# docker compose config colore en YAML
dcc() {
    if [[ -n $_bat && -t 1 ]]; then
        docker compose config "$@" | "$_bat" -l yaml --style=plain
    else
        docker compose config "$@"
    fi
}

# man en couleur : gras -> violet, souligne -> cyan
export MANPAGER='less -R --use-color -Dd+m -Du+c'
export MANROFFOPT='-P -c'

# docker ps colore selon l'etat (fonction pour accepter dps -a)
# sortie vers un pipe ou un fichier : texte brut, comme ls --color=auto
dps() {
    [[ -t 1 ]] || { docker ps "$@"; return; }
    docker ps "$@" --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' | awk '
        NR == 1                                   { print "\033[1;95m" $0 "\033[0m"; next }
        /\(unhealthy\)|\(Paused\)|  Restarting /  { print "\033[33m"   $0 "\033[0m"; next }
        /  Up /                                   { print "\033[32m"   $0 "\033[0m"; next }
        /  Exited |  Dead( |$)/                   { print "\033[31m"   $0 "\033[0m"; next }
        /  Created( |$)/                          { print "\033[90m"   $0 "\033[0m"; next }
                                                  { print }'
}

# docker images : en-tete violet, images sans tag (<none>) en gris
dimg() {
    [[ -t 1 ]] || { docker images "$@"; return; }
    docker images "$@" --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}\t{{.CreatedSince}}' | awk '
        NR == 1   { print "\033[1;95m" $0 "\033[0m"; next }
        /<none>/  { print "\033[90m"   $0 "\033[0m"; next }
                  { print }'
}

# une couleur par machine, calculee depuis son nom (meme calcul dans profile.ps1)
_couleur_machine() {
    local nom=${HOSTNAME%%.*} somme=0 i code
    local palette=(32 33 36 92 93 96)
    nom=${nom,,}
    for ((i = 0; i < ${#nom}; i++)); do
        printf -v code '%d' "'${nom:i:1}"
        somme=$((somme + code))
    done
    echo "${palette[somme % ${#palette[@]}]}"
}

if [[ $EUID -eq 0 ]]; then _c_user='1;91'; else _c_user='95'; fi
_c_host=$(_couleur_machine)

for _f in /usr/lib/git-core/git-sh-prompt /usr/share/git-core/contrib/completion/git-prompt.sh; do
    if [[ -r $_f ]]; then . "$_f"; break; fi
done
unset _f

_avant_prompt() {
    _branche=''
    if declare -F __git_ps1 >/dev/null; then _branche=$(__git_ps1 ' (%s)'); fi
}
PROMPT_COMMAND="_avant_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

PS1="\n\[\e[${_c_user}m\]\u\[\e[0m\]\[\e[${_c_host}m\]@\h\[\e[0m\] \[\e[1m\]\w\[\e[0m\]\[\e[90m\]\${_branche}\[\e[0m\]\n\[\e[${_c_user}m\]\\$\[\e[0m\] \[\e[94m\]"
PS0='\e[0m'

_resume() {
    local os up dock='' run all
    os=$(. /etc/os-release 2>/dev/null && echo "$ID $VERSION_ID")
    up=$(uptime -p 2>/dev/null)
    if command -v docker >/dev/null; then
        run=$(timeout 2 docker ps -q 2>/dev/null | wc -l)
        all=$(timeout 2 docker ps -aq 2>/dev/null | wc -l)
        (( all > 0 )) && dock="  |  docker $run/$all en marche"
    fi
    printf '\e[90m%s  |  %s  |  %s  |  charge %s%s\e[0m\n' \
        "${HOSTNAME%%.*}" "${os:-?}" "${up:-?}" "$(cut -d' ' -f1 /proc/loadavg 2>/dev/null)" "$dock"
}
_resume
