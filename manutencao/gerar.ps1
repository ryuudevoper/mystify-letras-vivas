<#
.SYNOPSIS
Cria a diferença entre um Mystify oficial e o modificado, e a registra em versoes.json.
.EXAMPLE
.\manutencao\gerar.ps1 -Versao 0.9.3 -Modificacoes 1.2.2 -Original .\Mystify-0.9.3-Portable.exe -Modificado .\target\release\Mystify.exe
#>
param(
    [Parameter(Mandatory)][string]$Versao,
    # A versão do Letras Vivas, a mesma que está em crates/mystify/src/adapted.rs.
    [Parameter(Mandatory)][string]$Modificacoes,
    [Parameter(Mandatory)][string]$Original,
    [Parameter(Mandatory)][string]$Modificado,
    # O app do celular da mesma versão. O arquivo tem de estar na release do fork com o nome abaixo.
    [string]$Apk
)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot
. (Join-Path $raiz 'diferenca.ps1')
$Original = (Resolve-Path -LiteralPath $Original).ProviderPath
$Modificado = (Resolve-Path -LiteralPath $Modificado).ProviderPath
# O app compara a versão escrita nele com a da lista. Se fossem diferentes, ofereceria a mesma atualização para sempre.
$texto = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($Modificado))
if (-not $texto.Contains("living-lyrics/$Modificacoes")) { throw "Este programa não é o Letras Vivas $Modificacoes." }
# O que mudou, em novidades.json: { "pt": ["..."], "en": ["..."] }
$novidades = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'novidades.json') -Raw -Encoding UTF8 | ConvertFrom-Json

$nome = "$Versao-$Modificacoes.delta"
$saida = Join-Path $raiz "diferencas\$nome"
if (Test-Path -LiteralPath $saida) { Remove-Item -LiteralPath $saida }

[LetrasVivas.Delta]::Criar($Original, $Modificado, $saida)

$teste = Join-Path ([IO.Path]::GetTempPath()) "$([guid]::NewGuid()).exe"
try {
    [LetrasVivas.Delta]::Aplicar($Original, $saida, $teste)
    if ((Get-Soma $teste) -ne (Get-Soma $Modificado)) { throw 'A diferença não refaz o programa modificado.' }
} finally {
    if (Test-Path -LiteralPath $teste) { Remove-Item -LiteralPath $teste }
}

$lista = Join-Path $raiz 'versoes.json'
$versoes = @()
if (Test-Path -LiteralPath $lista) {
    $versoes = @((Get-Content -LiteralPath $lista -Raw -Encoding UTF8 | ConvertFrom-Json).versoes)
}
$modificado = Get-Soma $Modificado
$mesma = $versoes | Where-Object { $_.versao -eq $Versao } | Select-Object -First 1
$anteriores = @(@($mesma.anteriores) + $mesma.modificado | Where-Object { $_ -and $_ -ne $modificado } | Select-Object -Unique)
# As anteriores ficam: um app que leu a lista antes desta versão ainda vai buscar a que viu nela.
Get-ChildItem (Join-Path $raiz 'diferencas') -Filter "$Versao-*.delta" | Sort-Object LastWriteTime -Descending | Select-Object -Skip 4 | Remove-Item
$versoes = @([ordered]@{
    versao = $Versao; modificacoes = $Modificacoes; original = Get-Soma $Original; modificado = $modificado
    diferenca = $nome; somaDiferenca = Get-Soma $saida
    tamanho = (Get-Item -LiteralPath $Original).Length; tamanhoDiferenca = (Get-Item -LiteralPath $saida).Length
    anteriores = $anteriores; novidades = $novidades
}) + @($versoes | Where-Object { $_.versao -ne $Versao })
if ($Apk) {
    $arquivo = "Mystify-$Versao-LetrasVivas-$Modificacoes.apk"
    $versoes[0].apk = [ordered]@{
        url = "https://github.com/ryuudevoper/Mystify/releases/download/letras-vivas-$Versao-$Modificacoes/$arquivo"
        soma = Get-Soma $Apk; tamanho = (Get-Item -LiteralPath $Apk).Length
    }
}
[IO.File]::WriteAllText($lista, (@{ versoes = $versoes } | ConvertTo-Json -Depth 6), (New-Object Text.UTF8Encoding $false))
'{0}: {1:N1} MB' -f $nome, ((Get-Item -LiteralPath $saida).Length / 1MB)
