<#
.SYNOPSIS
Cria a diferença entre um Mystify oficial e o modificado, e a registra em versoes.json.
.EXAMPLE
.\manutencao\gerar.ps1 -Versao 0.9.2 -Original .\Mystify-0.9.2-Portable.exe -Modificado .\target\release\Mystify.exe
#>
param(
    [Parameter(Mandatory)][string]$Versao,
    [Parameter(Mandatory)][string]$Original,
    [Parameter(Mandatory)][string]$Modificado
)
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot
. (Join-Path $raiz 'diferenca.ps1')
$Original = (Resolve-Path -LiteralPath $Original).ProviderPath
$Modificado = (Resolve-Path -LiteralPath $Modificado).ProviderPath
$nome = "$Versao.delta"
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
    $versoes = @((Get-Content -LiteralPath $lista -Raw -Encoding UTF8 | ConvertFrom-Json).versoes | Where-Object { $_.versao -ne $Versao })
}
$versoes = @([ordered]@{
    versao = $Versao; original = Get-Soma $Original; modificado = Get-Soma $Modificado
    diferenca = $nome; somaDiferenca = Get-Soma $saida
}) + $versoes
[IO.File]::WriteAllText($lista, (@{ versoes = $versoes } | ConvertTo-Json -Depth 4), (New-Object Text.UTF8Encoding $false))
'{0}: {1:N1} MB' -f $nome, ((Get-Item -LiteralPath $saida).Length / 1MB)
