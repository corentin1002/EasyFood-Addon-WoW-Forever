# EasyFood : fabrique le zip d'une version publiée (CurseForge, release GitHub), depuis son étiquette git.
#
# Usage (PowerShell, depuis le dossier de l'addon) :
#   .\tools\package.ps1                  # version lue dans EasyFood.toc (## Version:), étiquette v<version>
#   .\tools\package.ps1 -Version 1.0.1   # une version précise
#   .\tools\package.ps1 -SkipTests       # sans lancer les tests (déconseillé)
#   .\tools\package.ps1 -Out <dossier>   # où écrire le zip (par défaut : le dossier parent du dépôt)
#
# Le zip contient un dossier EasyFood/ avec seulement : EasyFood.toc, les .lua, Locales/*.lua, LICENSE,
# CHANGELOG-EN.md (même contenu que le paquet du BigWigs Packager, voir .pkgmeta). Chemins avec "/" dans le zip
# (Compress-Archive de Windows PowerShell 5.1 met des "\", mal lus hors de Windows).
param(
  [string]$Version,
  [string]$Out,
  [switch]$SkipTests
)
$ErrorActionPreference = "Stop"
$repo = Split-Path $PSScriptRoot
Set-Location $repo

function Stop-Package([string]$msg) { Write-Host "ERREUR : $msg" -ForegroundColor Red; exit 1 }

# 1. Version et étiquette
if (-not $Version) {
  $line = Select-String -Path "EasyFood.toc" -Pattern '^## Version:\s*(\S+)' | Select-Object -First 1
  if (-not $line) { Stop-Package "pas de ligne '## Version:' dans EasyFood.toc" }
  $Version = $line.Matches[0].Groups[1].Value
}
$tag = "v$Version"
git rev-parse -q --verify "refs/tags/$tag" | Out-Null
if ($LASTEXITCODE -ne 0) { Stop-Package "l'étiquette $tag n'existe pas (git tag -a $tag -m ""EasyFood $Version"")" }
if (-not $Out) { $Out = Split-Path $repo }
$zip = Join-Path $Out "EasyFood-$tag.zip"
Write-Host "EasyFood $Version (étiquette $tag) -> $zip"

# 2. Copie propre de la version étiquetée (sans les modifications en cours)
$work = Join-Path $env:TEMP "easyfood-package-$tag"
if (Test-Path $work) { git worktree remove --force $work 2>$null; Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue }
git worktree add --detach $work $tag | Out-Null
try {
  # La version du .toc de l'étiquette doit être celle demandée
  $tocVersion = (Select-String -Path "$work\EasyFood.toc" -Pattern '^## Version:\s*(\S+)').Matches[0].Groups[1].Value
  if ($tocVersion -ne $Version) { Stop-Package "le .toc de $tag dit $tocVersion, pas $Version" }
  if (-not (Select-String -Path "$work\CHANGELOG-EN.md" -Pattern ([regex]::Escape("## $Version")) -Quiet)) {
    Stop-Package "CHANGELOG-EN.md de $tag n'a pas d'entrée '## $Version'"
  }

  # 3. Tests (LuaJIT), sur la version étiquetée
  if (-not $SkipTests) {
    $lj = (Get-Command luajit -ErrorAction SilentlyContinue).Source
    if (-not $lj) { $lj = Join-Path $env:LOCALAPPDATA "Programs\LuaJIT\bin\luajit.exe" }
    if (-not (Test-Path $lj)) { Stop-Package "LuaJIT introuvable (winget install DEVCOM.LuaJIT), ou relancer avec -SkipTests" }
    if (Test-Path "$work\tests\run.lua") {
      Push-Location $work
      & $lj tests/run.lua | Select-Object -Last 1
      $code = $LASTEXITCODE
      Pop-Location
      if ($code -ne 0) { Stop-Package "des tests échouent : rien n'est publié" }
    } else {
      Write-Host "(pas de tests dans $tag)"
    }
  }

  # 4. Fichiers du paquet : ceux que le jeu charge (.toc) + LICENSE + CHANGELOG-EN.md
  $files = @("EasyFood.toc", "LICENSE", "CHANGELOG-EN.md")
  foreach ($l in Get-Content "$work\EasyFood.toc") {
    if ($l -match '^\s*([^#].*\.lua)\s*$') { $files += $Matches[1].Trim() }
  }
  foreach ($f in $files) { if (-not (Test-Path (Join-Path $work $f))) { Stop-Package "fichier absent : $f" } }

  # 5. Zip, chemins en "/"
  Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
  if (Test-Path $zip) { Remove-Item $zip -Force }
  $archive = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
  try {
    foreach ($f in $files) {
      $entry = "EasyFood/" + ($f -replace '\\', '/')
      [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, (Join-Path $work $f), $entry)
    }
  } finally { $archive.Dispose() }
} finally {
  git worktree remove --force $work | Out-Null
}

# 6. Contrôle du contenu
$check = [System.IO.Compression.ZipFile]::OpenRead($zip)
try { $names = $check.Entries | ForEach-Object FullName } finally { $check.Dispose() }
$names | ForEach-Object { "  $_" }
Write-Host ("OK : {0} fichiers, {1:N0} octets" -f $names.Count, (Get-Item $zip).Length) -ForegroundColor Green
