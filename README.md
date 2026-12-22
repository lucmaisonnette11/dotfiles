# dotfiles

Ma config de shell, la même sur toutes mes machines : un `git clone`, un script, c'est fait.

## Contenu

| Fichier | Rôle |
|---|---|
| `bash/luc.bash` | prompt, historique horodaté, couleurs `ls`/`grep`/`ip`/`diff`/`man`, `bat`, `cls`, ligne d'état à la connexion |
| `bash/docker.bash` | `dc`, `dps`, `dimg`, `dcc` : chargé seulement si docker est installé |
| `bat/config` | un `.conf` rangé dans un dossier `nginx` s'affiche en syntaxe nginx |
| `nano/nanorc` | numéros de ligne, Tab en espaces (YAML), indentation automatique |
| `windows/profile.ps1` | le même prompt pour PowerShell, saisie colorée |
| `install.sh`, `windows/install.ps1` | branchent le tout sans rien écraser |

## Le prompt

```
root@caterham ~/portfolio (main)
# _
```

- **utilisateur** : violet pour moi, rouge gras pour root (ou admin sous Windows) ;
- **@machine** : une couleur calculée à partir du nom de la machine. Chaque serveur a la sienne, toujours la même, et le calcul est identique sous bash et PowerShell ;
- **dossier** en gras, **branche git** en gris quand je suis dans un dépôt ;
- **2e ligne** : `$`, `#` ou `>`, puis la saisie en bleu. La sortie des commandes reste en couleur normale.

À la connexion, une ligne grise résume la machine :

```
caterham  |  debian 13  |  up 5 days, 3 hours  |  charge 0.04  |  docker 1/1 en marche
```

## Installer

Linux, pour l'utilisateur courant (à refaire pour chaque utilisateur, ex. root et user0), en une ligne qui installe ou met à jour :

```
curl -fsSL https://raw.githubusercontent.com/lucmaisonnette11/dotfiles/main/bootstrap.sh | bash && source ~/.bashrc
```

Depuis le PC : `Ctrl+Shift+I` dans Windows Terminal tape cette ligne dans la session SSH ; `dotvm` dans PowerShell la copie dans le presse-papiers.

Windows :

```
git clone https://github.com/lucmaisonnette11/dotfiles.git $HOME\Documents\dotfiles
& $HOME\Documents\dotfiles\windows\install.ps1
```

Les installeurs ajoutent **une ligne** qui charge le fichier du dépôt. Ils ne remplacent rien, et on peut les relancer sans risque.

## Mettre à jour

Je modifie un fichier, je commit et je push. Sur chaque machine : `git pull` dans le dossier, puis une nouvelle session.
