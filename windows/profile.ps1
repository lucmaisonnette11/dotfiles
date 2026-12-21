# dotfiles - PowerShell

function Get-CouleurMachine {
    $palette = 32, 33, 36, 92, 93, 96
    $somme = 0
    foreach ($c in $env:COMPUTERNAME.ToLower().ToCharArray()) { $somme += [int]$c }
    $palette[$somme % $palette.Count]
}

$global:CouleurHote = Get-CouleurMachine
$global:EstAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
                   ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

function prompt {
    $codeAvant = $global:LASTEXITCODE
    $e = [char]27
    $cUser = if ($EstAdmin) { '1;91' } else { '95' }
    $fin   = if ($EstAdmin) { '#' } else { '>' }
    $dir   = $PWD.Path -replace ('^' + [regex]::Escape($HOME)), '~'

    $branche = ''
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $b = git branch --show-current 2>$null
        if ($b) { $branche = " ($b)" }
    }
    $global:LASTEXITCODE = $codeAvant

    "`n$e[${cUser}m$env:USERNAME$e[0m$e[${CouleurHote}m@$($env:COMPUTERNAME.ToLower())$e[0m " +
    "$e[1m$dir$e[0m$e[90m$branche$e[0m`n$e[${cUser}m$fin$e[0m "
}

# copie la commande d'installation des dotfiles, a coller dans une VM
function dotvm {
    Set-Clipboard 'curl -fsSL https://raw.githubusercontent.com/lucmaisonnette11/dotfiles/main/bootstrap.sh | bash && source ~/.bashrc'
    "Commande copiee : colle-la dans la session SSH (clic droit), puis Entree."
}

if (Get-Module PSReadLine) {
    $e = [char]27
    Set-PSReadLineOption -Colors @{
        Default   = "$e[94m"
        Command   = "$e[1;94m"
        Parameter = "$e[36m"
        String    = "$e[33m"
        Variable  = "$e[32m"
        Comment   = "$e[90m"
    }
}
