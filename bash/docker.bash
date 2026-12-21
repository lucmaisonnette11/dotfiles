# module docker (charge par luc.bash si docker est installe)

alias dc='docker compose'

# docker compose config colore en YAML
dcc() {
    if [[ -n $_bat && -t 1 ]]; then
        docker compose config "$@" | "$_bat" -l yaml --style=plain
    else
        docker compose config "$@"
    fi
}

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
