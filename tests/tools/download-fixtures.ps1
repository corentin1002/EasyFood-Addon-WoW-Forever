# EasyFood : télécharge les infobulles WoW Forever (Wowhead) des objets de test, puis refait tests\fixtures.lua.
# Usage (PowerShell, depuis le dossier de l'addon) :  .\tests\tools\download-fixtures.ps1
# Ne sert que si on ajoute des objets à la liste de make-fixtures.pl ; fixtures.lua est déjà dans le dépôt.
$root = Split-Path (Split-Path $PSScriptRoot)
$dir = Join-Path $env:TEMP "easyfood-fixtures"
New-Item -ItemType Directory $dir -Force | Out-Null
$perl = "C:\Program Files\Git\usr\bin\perl.exe"
$ids = (& $perl "$PSScriptRoot\make-fixtures.pl" --list).Trim() -split " "
$langs = @{ en = ""; fr = "fr/"; de = "de/"; es = "es/"; mx = "mx/"; pt = "pt/"; ru = "ru/"; ko = "ko/"; tw = "tw/" }
foreach ($id in $ids) {
  foreach ($l in $langs.Keys) {
    $f = Join-Path $dir "$l-$id.json"
    if (Test-Path $f) { continue }
    $url = "https://nether.wowhead.com/forever/$($langs[$l])tooltip/item/$id"
    try { Invoke-WebRequest -UseBasicParsing $url -OutFile $f } catch { Write-Warning "$l $id : $_" }
  }
}
$out = Join-Path $root "tests\fixtures.lua"
& $perl "$PSScriptRoot\make-fixtures.pl" $dir $out
"fixtures : $out"
