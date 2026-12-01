# Zkopiruje textury z nainstalovaneho Minecraftu do slozky "textures" jako BMP.
# Spust pres nacti_textury.bat ve slozce, kde je minecraft.exe.
Set-Location $PSScriptRoot
Add-Type -AssemblyName System.IO.Compression.FileSystem, System.Drawing

$names = 'grass_block_top','grass_block_side','dirt','stone','oak_log','oak_log_top',
         'oak_leaves','sand','oak_planks','coal_ore','iron_ore','lava_still'

$dir = Join-Path $env:APPDATA '.minecraft\versions'
$ver = Get-ChildItem $dir -Directory -ErrorAction SilentlyContinue |
       Where-Object { Test-Path (Join-Path $_.FullName "$($_.Name).jar") } |
       Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ver) {
    Write-Host "Nenasel jsem Minecraft v $dir. Spust aspon jednou Minecraft Launcher a hru." -ForegroundColor Red
    Read-Host "Enter = konec"; exit 1
}
$jar = Join-Path $ver.FullName "$($ver.Name).jar"
Write-Host "Beru textury z verze $($ver.Name)"

New-Item -ItemType Directory -Force textures | Out-Null
$zip = [IO.Compression.ZipFile]::OpenRead($jar)
$ok = 0
foreach ($n in $names) {
    $e = $zip.GetEntry("assets/minecraft/textures/block/$n.png")
    if (-not $e) { Write-Host "  chybi: $n" -ForegroundColor Yellow; continue }
    $s = $e.Open()
    $img = [Drawing.Image]::FromStream($s)
    $bmp = New-Object Drawing.Bitmap $img
    $bmp.Save((Join-Path $PWD "textures\$n.bmp"), [Drawing.Imaging.ImageFormat]::Bmp)
    $bmp.Dispose(); $img.Dispose(); $s.Dispose()
    Write-Host "  ok: $n" -ForegroundColor Green
    $ok++
}
$zip.Dispose()
Write-Host "Hotovo, $ok z $($names.Count) textur je ve slozce textures."
Read-Host "Enter = konec"
