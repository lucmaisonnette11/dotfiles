# dotfiles de Luc - PowerShell (Windows)
# Charge par $PROFILE via une seule ligne (voir install.ps1).
# Meme prompt que bash/luc.bash : meme mise en page, meme couleur par machine.

function Get-LucCouleurMachine {
    $palette = 32, 33, 36, 92, 93, 96    # ni rouge (admin) ni violet (moi)
    $somme = 0
    foreach ($c in $env:COMPUTERNAME.ToLower().ToCharArray()) { $somme += [int]$c }
    $palette[$somme % $palette.Count]
}

$global:LucCouleurHote = Get-LucCouleurMachine
$global:LucAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
                   ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

function prompt {
    $codeAvant = $global:LASTEXITCODE   # git ci-dessous le modifierait : on le rend apres
    $e = [char]27
    $cUser = if ($LucAdmin) { '1;91' } else { '95' }
    $fin   = if ($LucAdmin) { '#' } else { '>' }
    $dir   = $PWD.Path -replace ('^' + [regex]::Escape($HOME)), '~'

    $branche = ''
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $b = git branch --show-current 2>$null
        if ($b) { $branche = " ($b)" }
    }
    $global:LASTEXITCODE = $codeAvant

    "`n$e[${cUser}m$env:USERNAME$e[0m$e[${LucCouleurHote}m@$($env:COMPUTERNAME.ToLower())$e[0m " +
    "$e[1m$dir$e[0m$e[90m$branche$e[0m`n$e[${cUser}m$fin$e[0m "
}

# Saisie coloree morceau par morceau (PSReadLine, absent des PowerShell non interactifs)
if (Get-Module PSReadLine) {
    $e = [char]27
    Set-PSReadLineOption -Colors @{
        Default   = "$e[94m"     # texte tape : bleu, comme sous bash
        Command   = "$e[1;94m"   # nom de commande : bleu gras
        Parameter = "$e[36m"     # -Parametre
        String    = "$e[33m"     # 'chaine'
        Variable  = "$e[32m"     # $variable
        Comment   = "$e[90m"     # # commentaire
    }
}
