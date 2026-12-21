# dotfiles de Luc - bash
# Charge depuis ~/.bashrc par une seule ligne (voir install.sh).

# Rien a faire si le shell n'est pas interactif (scp, scripts, cron...)
[[ $- == *i* ]] || return


# Historique : long, horodate, jamais ecrase
# -> `history | grep docker` retrouve ce que j'ai tape, et QUAND (comptes rendus de TP)
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth           # pas de doublons ; une commande precedee d'un espace n'est pas gardee
HISTTIMEFORMAT='%d/%m %H:%M  '
shopt -s histappend              # plusieurs sessions ouvertes : on ajoute, on n'ecrase pas


# Couleurs et raccourcis
if command -v dircolors >/dev/null; then eval "$(dircolors -b)"; fi
alias ls='ls --color=auto'
alias ll='ls -lh'
alias la='ls -lAh'
alias grep='grep --color=auto'

# Docker. `type dps` / `type dc` montrent ce qu'ils lancent vraiment.
alias dc='docker compose'

# dps : docker ps en tableau lisible, colore selon l'etat.
#   en-tete violet | en marche vert | souci (unhealthy, pause, redemarre) jaune
#   arrete rouge   | cree mais jamais lance gris
# Fonction et pas alias : les options passent derriere (dps -a).
# L'ordre des tests compte : "Up 2 min (unhealthy)" doit sortir jaune, pas vert.
dps() {
    docker ps "$@" --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' | awk '
        NR == 1                                   { print "\033[1;95m" $0 "\033[0m"; next }
        /\(unhealthy\)|\(Paused\)|  Restarting /  { print "\033[33m"   $0 "\033[0m"; next }
        /  Up /                                   { print "\033[32m"   $0 "\033[0m"; next }
        /  Exited |  Dead( |$)/                   { print "\033[31m"   $0 "\033[0m"; next }
        /  Created( |$)/                          { print "\033[90m"   $0 "\033[0m"; next }
                                                  { print }'
}


# Prompt
#
#   root@caterham ~/portfolio (main)
#   # _
#
# utilisateur : violet pour moi, rouge gras pour root
# @machine    : couleur calculee depuis le nom -> chaque serveur a la sienne,
#               la meme a chaque connexion (meme calcul dans windows/profile.ps1)
# 2e ligne    : $ ou #, puis la saisie en bleu ; PS0 remet la couleur avant la sortie

_luc_couleur_machine() {
    local nom=${HOSTNAME%%.*} somme=0 i code
    local palette=(32 33 36 92 93 96)    # ni rouge (root) ni violet (moi)
    nom=${nom,,}
    for ((i = 0; i < ${#nom}; i++)); do
        printf -v code '%d' "'${nom:i:1}"
        somme=$((somme + code))
    done
    echo "${palette[somme % ${#palette[@]}]}"
}

if [[ $EUID -eq 0 ]]; then _luc_c_user='1;91'; else _luc_c_user='95'; fi
_luc_c_host=$(_luc_couleur_machine)

# Branche git, si git est installe et fournit sa fonction de prompt
for _f in /usr/lib/git-core/git-sh-prompt /usr/share/git-core/contrib/completion/git-prompt.sh; do
    if [[ -r $_f ]]; then . "$_f"; break; fi
done
unset _f

# PROMPT_COMMAND est lance juste avant chaque prompt : il remplit une variable
# que PS1 affiche. Plus robuste qu'un $(...) dans PS1 (casse sous Git Bash).
_luc_avant_prompt() {
    _luc_branche=''
    if declare -F __git_ps1 >/dev/null; then _luc_branche=$(__git_ps1 ' (%s)'); fi
}
PROMPT_COMMAND="_luc_avant_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

PS1="\n\[\e[${_luc_c_user}m\]\u\[\e[0m\]\[\e[${_luc_c_host}m\]@\h\[\e[0m\] \[\e[1m\]\w\[\e[0m\]\[\e[90m\]\${_luc_branche}\[\e[0m\]\n\[\e[${_luc_c_user}m\]\\$\[\e[0m\] \[\e[94m\]"
PS0='\e[0m'


# Une ligne d'etat a l'ouverture : machine, systeme, depuis quand, charge, conteneurs
_luc_resume() {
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
_luc_resume
