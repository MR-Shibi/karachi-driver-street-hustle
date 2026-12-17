param([string]$Godot='godot', [switch]$Windows)
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
function Invoke-GodotBuild {
    & $Godot --headless @args
    if ($LASTEXITCODE -ne 0) { throw "Godot failed" }
}
Invoke-GodotBuild --import
$tag = (git rev-parse --short HEAD).Trim()
if (git status --porcelain --untracked-files=no) { $tag += '-dev' }
$folder = "build/$tag"
New-Item -ItemType Directory -Force -Path "$folder/web" | Out-Null
Invoke-GodotBuild --export-release Web "$folder/web/index.html"
foreach($ext in 'html','js','wasm','pck') {
    if (!(Test-Path "$folder/web/index.$ext")) { throw "Missing $ext" }
}
if ($Windows) {
    New-Item -ItemType Directory -Force -Path "$folder/windows" | Out-Null
    Invoke-GodotBuild --export-release Windows "$folder/windows/Mind The Van.exe"
    Compress-Archive -Force -Path "$folder/windows/*" -DestinationPath "$folder/Mind The Van Windows.zip"
}
Compress-Archive -Force -Path "$folder/web/*" -DestinationPath "$folder/Mind The Van Web.zip"
Get-FileHash "$folder/*.zip" | Format-List
