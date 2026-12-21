# Branche le profil du depot dans $PROFILE. Relancable sans risque.
# L'ancien profil, s'il existe, est garde dans $PROFILE.bak.

$cible = Join-Path $PSScriptRoot 'profile.ps1'

if ((Test-Path $PROFILE) -and (Select-String -Path $PROFILE -SimpleMatch $cible -Quiet)) {
    "Profil : deja branche sur $cible"
    return
}

New-Item -ItemType Directory -Force (Split-Path $PROFILE) | Out-Null
if (Test-Path $PROFILE) {
    Copy-Item $PROFILE "$PROFILE.bak" -Force
    "Profil : ancien profil garde dans $PROFILE.bak"
}
Set-Content -Path $PROFILE -Encoding UTF8 -Value "# dotfiles`r`n. `"$cible`""
"Profil : branche sur $cible. Ouvre un nouvel onglet PowerShell."
