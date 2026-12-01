# =====================================================================
#  Laboratoire : Fond d'ecran du bureau + page d'accueil IE11 (GPO)
#  A lancer sur le CONTROLEUR DE DOMAINE, PowerShell ISE en ADMINISTRATEUR
#  Partie A = configuration (Parties 1 a 6) / Partie B = verification
#  Peut etre relance sans erreur (cree seulement ce qui manque)
# =====================================================================

Import-Module ActiveDirectory, GroupPolicy
$ErrorActionPreference = "Stop"

# ============================ VARIABLES ==============================
$dom     = Get-ADDomain
$nb      = $dom.NetBIOSName
$ou      = "OU=User_FE_PA,$($dom.DistinguishedName)"
$pwd     = ConvertTo-SecureString "Bonjour123" -AsPlainText -Force
$gpo     = "UserPCModGPO"
$img     = "C:\WPImage\Canada.jpg"
$groupes = "S-1-5-32-544","S-1-5-32-555"   # Administrateurs, Utilisateurs du Bureau a distance
$users   = @(
  @{ sam="profinf1084";   nom="Inf1084"   },   # Partie 1, etape 3
  @{ sam="profinf1085";   nom="Inf1085"   },   # Partie 1, etape 4 (utilisateur de TEST)
  @{ sam="profinf1084_1"; nom="Inf1084_1" }    # Compte teste par le prof (NE PAS SE CONNECTER)
)

# ===================== PARTIE A : CONFIGURATION ======================

# ---- Partie 1, etape 1 : OU User_FE_PA a la racine du domaine ----
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq 'User_FE_PA'")) {
  New-ADOrganizationalUnit -Name "User_FE_PA" -Path $dom.DistinguishedName
  Write-Host "OU User_FE_PA creee" -F Green
}

# ---- Partie 1, etape 2 : modele _Modele USERGPO ----
#  Full name _Modele USERGPO / Logon _ModeleUSERGPO / Bonjour123
#  Compte desactive / pas de changement de mdp / Remote Desktop Users + Administrators
if (-not (Get-ADUser -Filter "SamAccountName -eq '_ModeleUSERGPO'")) {
  New-ADUser -Name "_Modele USERGPO" -DisplayName "_Modele USERGPO" `
    -SamAccountName "_ModeleUSERGPO" -UserPrincipalName "_ModeleUSERGPO@$($dom.DNSRoot)" `
    -Path $ou -AccountPassword $pwd -Enabled $false -ChangePasswordAtLogon $false
  Write-Host "Modele _Modele USERGPO cree (desactive)" -F Green
}
$groupes | ForEach-Object { Add-ADGroupMember -Identity $_ -Members "_ModeleUSERGPO" }

# ---- Partie 1, etapes 3 et 4 : utilisateurs crees a partir du modele ----
#  Prenom Prof / Nom Inf1084, Inf1085 / Bonjour123 / comptes ACTIVES
$modele = Get-ADUser "_ModeleUSERGPO"
$users | ForEach-Object {
  $sam = $_.sam
  if (-not (Get-ADUser -Filter "SamAccountName -eq '$sam'")) {
    New-ADUser -Instance $modele -Name "Prof $($_.nom)" -GivenName "Prof" -Surname $_.nom `
      -DisplayName "Prof $($_.nom)" -SamAccountName $sam `
      -UserPrincipalName "$sam@$($dom.DNSRoot)" -Path $ou `
      -AccountPassword $pwd -Enabled $true -ChangePasswordAtLogon $false
    Write-Host "Utilisateur $sam cree" -F Green
  }
  $groupes | ForEach-Object { Add-ADGroupMember -Identity $_ -Members $sam }
}

# ---- Partie 2, etape 5 : GPO UserPCModGPO creee et liee au domaine ----
if (-not (Get-GPO -Name $gpo -ErrorAction SilentlyContinue)) {
  New-GPO -Name $gpo | Out-Null
  Write-Host "GPO $gpo creee" -F Green
}
if ((Get-GPInheritance $dom.DistinguishedName).GpoLinks.DisplayName -notcontains $gpo) {
  New-GPLink -Name $gpo -Target $dom.DistinguishedName -LinkEnabled Yes | Out-Null
  Write-Host "GPO liee au domaine" -F Green
}

# ---- Partie 3, etapes 6 et 7 : C:\WPImage partage en Lecture ----
New-Item -Path "C:\WPImage" -ItemType Directory -Force | Out-Null
if (-not (Get-SmbShare -Name "WPImage" -ErrorAction SilentlyContinue)) {
  New-SmbShare -Name "WPImage" -Path "C:\WPImage" -FullAccess "S-1-5-32-544" | Out-Null
  Write-Host "Partage WPImage cree" -F Green
}
"profinf1085","profinf1084","profinf1084_1" | ForEach-Object {
  Grant-SmbShareAccess -Name "WPImage" -AccountName "$nb\$_" -AccessRight Read -Force | Out-Null
}

# ---- Partie 3, etape 8 : image du drapeau du Canada nommee Canada ----
if (-not (Test-Path $img)) {
  Write-Warning "Image manquante : copie le drapeau du Canada dans $img puis relance ce script"
}

# ---- Partie 4, etapes 9 a 15 : Papier peint du Bureau ----
#  Config utilisateur > Strategies > Modeles d'admin > Bureau > Bureau > Papier peint du Bureau
#  Active / chemin local / style Remplir (4)
$sys = "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System"
Set-GPRegistryValue -Name $gpo -Key $sys -ValueName "Wallpaper"      -Type String -Value $img | Out-Null
Set-GPRegistryValue -Name $gpo -Key $sys -ValueName "WallpaperStyle" -Type String -Value "4" | Out-Null

# ---- Partie 5, etapes 18 a 22 : IE11 page d'accueil ----
#  Config utilisateur > Modeles d'admin > Composants Windows > Internet Explorer
#  "Desactiver la modification des parametres de la page d'accueil" = Active, www.rbcroyalbank.com
Set-GPRegistryValue -Name $gpo -Key "HKCU\Software\Policies\Microsoft\Internet Explorer\Control Panel" `
  -ValueName "HomePage" -Type DWord -Value 1 | Out-Null
Set-GPRegistryValue -Name $gpo -Key "HKCU\Software\Policies\Microsoft\Internet Explorer\Main" `
  -ValueName "Start Page" -Type String -Value "www.rbcroyalbank.com" | Out-Null

# ---- Partie 6, etape 23 : empecher de changer l'arriere-plan ----
#  Config utilisateur > Modeles d'admin > Panneau de configuration > Personnalisation
#  "Empecher la modification de l'arriere-plan du Bureau" = Active
Set-GPRegistryValue -Name $gpo -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop" `
  -ValueName "NoChangingWallPaper" -Type DWord -Value 1 | Out-Null

Write-Host "`nConfiguration terminee. Verification..." -F Cyan

# ===================== PARTIE B : VERIFICATION =======================
$ErrorActionPreference = "Continue"
function Check($txt, $ok) { if ($ok) { Write-Host "[OK]   $txt" -F Green } else { Write-Host "[FAIL] $txt" -F Red } }
$admins = (Get-ADGroupMember "S-1-5-32-544").SamAccountName
$rdp    = (Get-ADGroupMember "S-1-5-32-555").SamAccountName

Write-Host "`n--- Partie 1 ---" -F Cyan
Check "OU User_FE_PA existe" (Get-ADOrganizationalUnit -Filter "Name -eq 'User_FE_PA'")
$m = Get-ADUser -Filter "SamAccountName -eq '_ModeleUSERGPO'"
Check "Modele : nom = _Modele USERGPO" ($m.Name -eq "_Modele USERGPO")
Check "Modele : dans User_FE_PA" ($m.DistinguishedName -like "*OU=User_FE_PA,*")
Check "Modele : desactive" ($m -and -not $m.Enabled)
Check "Modele : membre Administrateurs" ($admins -contains "_ModeleUSERGPO")
Check "Modele : membre Bureau a distance" ($rdp -contains "_ModeleUSERGPO")

$users | ForEach-Object {
  $sam = $_.sam
  $u = Get-ADUser -Filter "SamAccountName -eq '$sam'" -Properties pwdLastSet
  Check "$sam : existe" $u
  Check "$sam : prenom Prof / nom $($_.nom)" ($u.GivenName -eq "Prof" -and $u.Surname -eq $_.nom)
  Check "$sam : active" $u.Enabled
  Check "$sam : dans User_FE_PA" ($u.DistinguishedName -like "*OU=User_FE_PA,*")
  Check "$sam : pas de changement de mdp obligatoire" ($u.pwdLastSet -ne 0)
  Check "$sam : membre Administrateurs" ($admins -contains $sam)
  Check "$sam : membre Bureau a distance" ($rdp -contains $sam)
}

Write-Host "`n--- Partie 2 ---" -F Cyan
Check "GPO $gpo existe" (Get-GPO -Name $gpo -ErrorAction SilentlyContinue)
$lien = (Get-GPInheritance $dom.DistinguishedName).GpoLinks | Where-Object DisplayName -eq $gpo
Check "GPO liee au domaine et activee" ($lien -and $lien.Enabled)

Write-Host "`n--- Partie 3 ---" -F Cyan
Check "Dossier C:\WPImage" (Test-Path "C:\WPImage")
Check "Partage WPImage" (Get-SmbShare -Name WPImage -ErrorAction SilentlyContinue)
$acc = Get-SmbShareAccess -Name WPImage -ErrorAction SilentlyContinue
"profinf1085","profinf1084" | ForEach-Object {
  $n = "$nb\$_"
  Check "Partage : $_ en Lecture" ($acc | Where-Object { $_.AccountName -eq $n -and $_.AccessRight -eq "Read" })
}
Check "Image C:\WPImage\Canada.jpg presente" (Test-Path $img)

Write-Host "`n--- Parties 4, 5, 6 (valeurs dans la GPO) ---" -F Cyan
@(
  @("HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System","Wallpaper",$img),
  @("HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System","WallpaperStyle","4"),
  @("HKCU\Software\Policies\Microsoft\Internet Explorer\Control Panel","HomePage","1"),
  @("HKCU\Software\Policies\Microsoft\Internet Explorer\Main","Start Page","www.rbcroyalbank.com"),
  @("HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\ActiveDesktop","NoChangingWallPaper","1")
) | ForEach-Object {
  $v = Get-GPRegistryValue -Name $gpo -Key $_[0] -ValueName $_[1] -ErrorAction SilentlyContinue
  Check "$($_[1]) = $($_[2])" ($v -and "$($v.Value)".Trim([char]0) -eq $_[2])
}

Get-GPOReport -Name $gpo -ReportType Html -Path "$env:USERPROFILE\Desktop\UserPCModGPO.html"
Write-Host "`nRapport HTML : UserPCModGPO.html sur le Bureau" -F Cyan
Write-Host "Test final : connecte-toi avec profinf1085 (JAMAIS profinf1084 ni profinf1084_1)," -F Yellow
Write-Host "lance gpupdate /force, deconnecte-toi puis reconnecte-toi." -F Yellow
