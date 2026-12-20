param([string]$Godot='godot', [switch]$Windows)
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
function Invoke-GodotBuild {
    & $Godot --headless @args
    if ($LASTEXITCODE -ne 0) { throw "Godot failed" }
}
New-Item -ItemType Directory -Force -Path build | Out-Null
if (!(Test-Path build/.gdignore)) { New-Item -ItemType File build/.gdignore | Out-Null }
Invoke-GodotBuild --import
$tag = 'local'
if ((Test-Path .git) -and (Get-Command git -ErrorAction SilentlyContinue)) {
    $tag = (git rev-parse --short HEAD).Trim()
    if (git status --porcelain) { $tag += '-dev' }
}
$folder = "build/$tag"
New-Item -ItemType Directory -Force -Path "$folder/web" | Out-Null
& $Godot --headless -s tools/notices.gd -- "$folder/NOTICES.txt"
if ($LASTEXITCODE -ne 0 -or !(Test-Path "$folder/NOTICES.txt")) { throw "Notice generation failed" }
Get-Content "assets/fonts/OFL.txt" -Raw -Encoding UTF8 | Add-Content "$folder/NOTICES.txt" -Encoding UTF8
Invoke-GodotBuild --export-release Web "$folder/web/index.html"
foreach($ext in 'html','js','wasm','pck') {
    if (!(Test-Path "$folder/web/index.$ext")) { throw "Missing $ext" }
}
$indexPath = "$folder/web/index.html"
$index = Get-Content $indexPath -Raw -Encoding UTF8
$loading = Get-Content tools/loading.html -Raw -Encoding UTF8
if (!$index.Contains('<div id="status">')) { throw 'Godot Web shell changed' }
$index = $index.Replace('<div id="status">',$loading.Replace('RELEASE_ID',$tag))
Set-Content -LiteralPath $indexPath -Value $index -Encoding utf8
Set-Content -LiteralPath "$folder/web/BUILD.txt" -Value "Mind The Van 0.12.0 $tag" -Encoding utf8
Copy-Item -LiteralPath "$folder/NOTICES.txt" -Destination "$folder/web/NOTICES.txt"
if ($Windows) {
    New-Item -ItemType Directory -Force -Path "$folder/windows" | Out-Null
    Invoke-GodotBuild --export-release Windows "$folder/windows/Mind The Van.exe"
    Copy-Item -LiteralPath "$folder/NOTICES.txt" -Destination "$folder/windows/NOTICES.txt"
    Copy-Item -LiteralPath "$folder/web/BUILD.txt" -Destination "$folder/windows/BUILD.txt"
    Compress-Archive -Force -Path "$folder/windows/*" -DestinationPath "$folder/Mind The Van Windows.zip"
}
Compress-Archive -Force -Path "$folder/web/*" -DestinationPath "$folder/Mind The Van Web.zip"
Get-FileHash "$folder/*.zip" | Format-List
