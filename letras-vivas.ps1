<#
.SYNOPSIS
Aplica o Letras Vivas no Mystify oficial já instalado, ou desfaz.
.EXAMPLE
.\letras-vivas.ps1 aplicar
.\letras-vivas.ps1 desfazer
.\letras-vivas.ps1 estado
.\letras-vivas.ps1 aplicar -Caminho "D:\Programas\Mystify-Portable.exe"
#>
param(
    [ValidateSet('aplicar', 'desfazer', 'estado')][string]$Acao = 'aplicar',
    # Para a versão portátil, que o Windows não sabe onde está.
    [string]$Caminho,
    # Fecha o Mystify sem perguntar.
    [switch]$Fechar
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'diferenca.ps1')

function Find-Mystify {
    if ($Caminho) {
        if (-not (Test-Path -LiteralPath $Caminho -PathType Leaf)) { throw "Não existe um arquivo em $Caminho" }
        return (Resolve-Path -LiteralPath $Caminho).ProviderPath
    }
    $chave = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Mystify' -ErrorAction SilentlyContinue
    if ($chave.InstallLocation) {
        $exe = Join-Path $chave.InstallLocation 'Mystify.exe'
        if (Test-Path -LiteralPath $exe) { return $exe }
    }
    throw "Não achei o Mystify instalado. Instale a versão oficial ou, se usa a portátil, indique o arquivo com -Caminho."
}

# Só pede para fechar, como o X da janela. Nunca encerra à força.
function Close-Mystify([string]$Exe) {
    $abertos = @(Get-Process | Where-Object { $_.Path -eq $Exe })
    if (-not $abertos) { return $false }
    if (-not $Fechar -and (Read-Host 'O Mystify está aberto e a música vai parar. Posso fechar? (S/N)') -notmatch '^\s*[sS]') {
        throw 'Nada foi alterado. Feche o Mystify e rode de novo.'
    }
    foreach ($p in $abertos) {
        [void]$p.CloseMainWindow()
        if (-not $p.WaitForExit(10000)) { throw 'O Mystify continua aberto. Saia dele pelo ícone perto do relógio e rode de novo.' }
    }
    return $true
}

# Troca o programa de uma vez só: ou fica o novo inteiro, ou continua o que estava.
function Set-Programa([string]$Exe, [string]$Novo) {
    $estavaAberto = Close-Mystify $Exe
    [IO.File]::Replace($Novo, $Exe, [NullString]::Value)
    if ($estavaAberto) { Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$Exe`"" }
}

try {
    $versoes = @((Get-Content -LiteralPath (Join-Path $PSScriptRoot 'versoes.json') -Raw -Encoding UTF8 | ConvertFrom-Json).versoes)
    $guardados = Join-Path $env:LOCALAPPDATA 'MystifyLetrasVivas\originais'
    $exe = Find-Mystify
    $soma = Get-Soma $exe
    $oficial = $versoes | Where-Object { $_.original -eq $soma } | Select-Object -First 1
    $aplicada = $versoes | Where-Object { $_.modificado -eq $soma } | Select-Object -First 1
    # Um Letras Vivas mais antigo sobre o mesmo Mystify.
    $antiga = $versoes | Where-Object { $_.anteriores -contains $soma } | Select-Object -First 1
    $novo = "$exe.letras-vivas"
    $aceitas = ($versoes | ForEach-Object { $_.versao }) -join ', '
    Write-Host "Mystify em $exe"

    switch ($Acao) {
        'estado' {
            if ($aplicada) { Write-Host "Letras Vivas $($aplicada.modificacoes) aplicado no Mystify $($aplicada.versao)." }
            elseif ($antiga) { Write-Host "Letras Vivas antigo no Mystify $($antiga.versao). Rode aplicar.cmd para ir para o $($antiga.modificacoes)." }
            elseif ($oficial) { Write-Host "Versão oficial $($oficial.versao), pronta para receber o Letras Vivas." }
            else { Write-Host "Versão não reconhecida. O Letras Vivas funciona na $aceitas." }
        }
        'aplicar' {
            if ($aplicada) { Write-Host "O Letras Vivas $($aplicada.modificacoes) já está aplicado no Mystify $($aplicada.versao)."; break }
            # O que há de novo parte do programa oficial, que ficou guardado.
            $base = $exe
            if ($antiga) {
                $base = Join-Path $guardados "$($antiga.versao)\Mystify.exe"
                if (-not (Test-Path -LiteralPath $base) -or (Get-Soma $base) -ne $antiga.original) {
                    throw 'Não achei o original guardado. Reinstale o Mystify oficial e aplique de novo.'
                }
                $oficial = $antiga
            }
            if (-not $oficial) {
                throw "Este Mystify não é uma versão oficial que o Letras Vivas conhece (aceita: $aceitas). Nada foi alterado."
            }
            $diferenca = Join-Path $PSScriptRoot "diferencas\$($oficial.diferenca)"
            if ((Get-Soma $diferenca) -ne $oficial.somaDiferenca) { throw 'O arquivo da diferença está incompleto. Baixe o projeto de novo.' }

            $pasta = Join-Path $guardados $oficial.versao
            $copia = Join-Path $pasta 'Mystify.exe'
            [void](New-Item -ItemType Directory -Force -Path $pasta)
            if ($base -ne $copia) { Copy-Item -LiteralPath $base -Destination $copia -Force }
            if ((Get-Soma $copia) -ne $oficial.original) { throw 'Não consegui guardar o original. Nada foi alterado.' }

            Write-Host 'Montando a versão modificada...'
            [LetrasVivas.Delta]::Aplicar($copia, $diferenca, $novo)
            if ((Get-Soma $novo) -ne $oficial.modificado) { throw 'O resultado não é o esperado. Nada foi alterado.' }
            Set-Programa $exe $novo
            Write-Host "Pronto. Letras Vivas $($oficial.modificacoes) aplicado no Mystify $($oficial.versao)." -ForegroundColor Green
            Write-Host 'Para voltar ao original, rode desfazer.cmd.'
        }
        'desfazer' {
            if ($oficial) { Write-Host 'O Mystify já é o original.'; break }
            if ($antiga) { $aplicada = $antiga }
            if (-not $aplicada) { throw 'Este Mystify não foi modificado pelo Letras Vivas. Nada foi alterado.' }
            $copia = Join-Path $guardados "$($aplicada.versao)\Mystify.exe"
            if (-not (Test-Path -LiteralPath $copia) -or (Get-Soma $copia) -ne $aplicada.original) {
                throw 'Não achei o original guardado. Reinstale o Mystify oficial para voltar a ele.'
            }
            Copy-Item -LiteralPath $copia -Destination $novo -Force
            if ((Get-Soma $novo) -ne $aplicada.original) { throw 'A cópia do original saiu incompleta. Nada foi alterado.' }
            Set-Programa $exe $novo
            Remove-Item -LiteralPath (Split-Path $copia) -Recurse
            Write-Host "Pronto. O Mystify $($aplicada.versao) voltou a ser o original." -ForegroundColor Green
        }
    }
} catch {
    if ($novo -and (Test-Path -LiteralPath $novo)) { Remove-Item -LiteralPath $novo }
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
