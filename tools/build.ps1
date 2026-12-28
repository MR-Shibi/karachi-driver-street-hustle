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
    if (git status --porcelain) { $tag += '-release' }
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
# Optional, pinned to the exact supported Godot JS wrapper. Different exports
# keep the stock linker. Never modify installed templates.
$jsPath="$folder/web/index.js"
if ((Get-FileHash $jsPath).Hash -eq 'C430D0E8FBFDBB756B1809EF7B5BB5A3131325ED100BD23C8FF9F353129BBD16' -and !$env:MTV_STOCK_WEB) {
    $js=Get-Content $jsPath -Raw -Encoding utf8
    # Let dual-GPU laptops request their faster adapter. The browser decides.
    $js=$js.Replace('powerPreference:webglPowerPreferences[powerPreference]', 'powerPreference:powerPreference?webglPowerPreferences[powerPreference]:"high-performance"')
    $code=Get-Content tools/scene_queue.js -Raw -Encoding utf8
    $code=$code.Replace('PROGRAM_BYTES',[Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path 'tools/scene-programs.gz').Path)))
    $js=$js.Replace('GLctx.shaderSource(GL.shaders[shader],source)','GL.shaders[shader].mtvText=source;GLctx.shaderSource(GL.shaders[shader],source)')
    $js=$js.Replace('GLctx.attachShader(GL.programs[program],GL.shaders[shader])','(GL.programs[program].mtvStages??=[]).push(GL.shaders[shader]);GLctx.attachShader(GL.programs[program],GL.shaders[shader])')
    $js=$js.Replace('GLctx.transformFeedbackVaryings(program,vars,bufferMode)','program.mtvFeedback=true;GLctx.transformFeedbackVaryings(program,vars,bufferMode)')
    $js=$js.Replace('GLctx.bindAttribLocation(GL.programs[program],','GL.programs[program].mtvBound=true;GLctx.bindAttribLocation(GL.programs[program],')
    $js=$js.Replace('GLctx.linkProgram(program);program.uniformLocsById','program=mtvQueue(GLctx,program,GL.programs);program.uniformLocsById')
    Set-Content -LiteralPath $jsPath -Value ($code+"`n"+$js) -Encoding utf8
}
$indexPath = "$folder/web/index.html"
$index = Get-Content $indexPath -Raw -Encoding UTF8
$loading = Get-Content tools/loading.html -Raw -Encoding UTF8
if (!$index.Contains('<div id="status">')) { throw 'Godot Web shell changed' }
$hints='<link rel="preload" href="index.wasm" as="fetch" crossorigin><link rel="preload" href="index.pck" as="fetch" crossorigin>'
$index = $index.Replace('</head>', $hints+'</head>')
$index = $index.Replace('<div id="status">',$loading.Replace('RELEASE_ID',$tag))
Set-Content -LiteralPath $indexPath -Value $index -Encoding utf8
$version = (Select-String -Path 'project.godot' -Pattern '^config/version="([^"]+)"$').Matches[0].Groups[1].Value
Set-Content -LiteralPath "$folder/web/BUILD.txt" -Value "Karachi Driver Street Hustle $version $tag" -Encoding utf8
Copy-Item -LiteralPath "$folder/NOTICES.txt" -Destination "$folder/web/NOTICES.txt"
if ($Windows) {
    New-Item -ItemType Directory -Force -Path "$folder/windows" | Out-Null
    Invoke-GodotBuild --export-release Windows "$folder/windows/Karachi Driver - Street Hustle.exe"
    Copy-Item -LiteralPath "$folder/NOTICES.txt" -Destination "$folder/windows/NOTICES.txt"
    Copy-Item -LiteralPath "$folder/web/BUILD.txt" -Destination "$folder/windows/BUILD.txt"
    Compress-Archive -Force -Path "$folder/windows/*" -DestinationPath "$folder/Karachi Driver - Street Hustle Windows.zip"
}
Compress-Archive -Force -Path "$folder/web/*" -DestinationPath "$folder/Karachi Driver - Street Hustle Web.zip"
Get-FileHash "$folder/*.zip" | Format-List
