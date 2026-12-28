# Baixa o Letras Vivas e aplica no Mystify instalado. Leia letras-vivas.ps1 para ver o que muda.
$ErrorActionPreference = 'Stop'
# A barra de progresso deixa o download muito mais lento.
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$repo = 'ryuudevoper/mystify-letras-vivas'
$pasta = Join-Path $env:LOCALAPPDATA 'MystifyLetrasVivas'
$programa = Join-Path $pasta 'programa'
$temp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid())
try {
    [void](New-Item -ItemType Directory -Path $temp)
    $zip = Join-Path $temp 'projeto.zip'
    Invoke-WebRequest "https://github.com/$repo/archive/refs/heads/main.zip" -OutFile $zip -UseBasicParsing
    Expand-Archive -LiteralPath $zip -DestinationPath $temp
    $baixado = (Get-ChildItem -LiteralPath $temp -Directory | Select-Object -First 1).FullName
    [void](New-Item -ItemType Directory -Force -Path $pasta)
    if (Test-Path -LiteralPath $programa) { Remove-Item -LiteralPath $programa -Recurse }
    Move-Item -LiteralPath $baixado -Destination $programa
} finally {
    Remove-Item -LiteralPath $temp -Recurse -ErrorAction SilentlyContinue
}
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $programa 'letras-vivas.ps1') aplicar
Write-Host "Para desfazer: $programa\desfazer.cmd"
