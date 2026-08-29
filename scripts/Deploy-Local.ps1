#requires -Version 5.1
<#
.SYNOPSIS
    Compila (opcional) e faz deploy rápido do obs-soundboard direto para a pasta
    de plugins do OBS, sem precisar gerar um instalador Inno Setup a cada mudança.

.DESCRIPTION
    Fluxo de desenvolvimento local:
      1. (Opcional, com -Build) Recompila o alvo obs-soundboard no build_x64 já configurado.
      2. Se o OBS Studio estiver rodando, fecha ele (necessário pra soltar o .dll travado).
      3. Copia obs-soundboard.dll + .pdb pra <PluginDir>\bin\64bit.
      4. Copia todo data\locale\*.ini pra <PluginDir>\data\locale.
      5. Se o OBS estava aberto no passo 2, reabre ele automaticamente.

    Reaproveita a pasta de plugins já existente (criada originalmente pelo instalador
    oficial) em vez de reinstalar do zero a cada iteração.

.PARAMETER Configuration
    Configuração de build usada (deve bater com a que foi compilada). Default: RelWithDebInfo.

.PARAMETER PluginDir
    Pasta de destino do plugin dentro de %ProgramData%\obs-studio\plugins.
    Default: obs-soundboard (a pasta "ativa" que o OBS carrega).

.PARAMETER Build
    Se presente, roda "cmake --build" antes de copiar os arquivos.

.PARAMETER NoRestart
    Se presente, não reabre o OBS automaticamente mesmo que este script tenha
    precisado fechá-lo.

.EXAMPLE
    .\scripts\Deploy-Local.ps1 -Build
    Recompila e reimplanta em C:\ProgramData\obs-studio\plugins\obs-soundboard,
    fechando/reabrindo o OBS automaticamente se necessário.
#>
[CmdletBinding()]
param(
    [ValidateSet('Debug', 'RelWithDebInfo', 'Release', 'MinSizeRel')]
    [string] $Configuration = 'RelWithDebInfo',

    [string] $PluginDir = 'obs-soundboard',

    [switch] $Build,

    [switch] $NoRestart
)

$ErrorActionPreference = 'Stop'

$ProjectRoot = Resolve-Path -Path "$PSScriptRoot\.."
$BuildDir = Join-Path $ProjectRoot 'build_x64'
$BuildOutDir = Join-Path $BuildDir $Configuration
$LocaleSrcDir = Join-Path $ProjectRoot 'data\locale'
$TargetRoot = Join-Path $env:ALLUSERSPROFILE "obs-studio\plugins\$PluginDir"
$TargetBinDir = Join-Path $TargetRoot 'bin\64bit'
$TargetLocaleDir = Join-Path $TargetRoot 'data\locale'

if (-not (Test-Path $BuildDir)) {
    throw "Pasta de build não encontrada em '$BuildDir'. Rode 'cmake --preset windows-x64' primeiro."
}

if ($Build) {
    Write-Host "==> Compilando ($Configuration)..." -ForegroundColor Cyan

    $cmake = Get-Command cmake -ErrorAction SilentlyContinue
    if (-not $cmake) {
        $bundled = "E:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
        if (Test-Path $bundled) { $cmake = $bundled } else { throw "cmake não encontrado no PATH nem no local padrão do VS." }
    } else {
        $cmake = $cmake.Source
    }

    & $cmake --build $BuildDir --config $Configuration
    if ($LASTEXITCODE -ne 0) { throw "Build falhou (exit code $LASTEXITCODE)." }
}

if (-not (Test-Path (Join-Path $BuildOutDir 'obs-soundboard.dll'))) {
    throw "obs-soundboard.dll não encontrado em '$BuildOutDir'. Compile antes (use -Build) ou confira a Configuration."
}

function Get-ObsExePath {
    $installDir = (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\OBS Studio' -ErrorAction SilentlyContinue).'(default)'
    if (-not $installDir) {
        $installDir = (Get-ItemProperty 'HKLM:\SOFTWARE\OBS Studio' -ErrorAction SilentlyContinue).'(default)'
    }
    if (-not $installDir) { return $null }
    $exe = Join-Path $installDir 'bin\64bit\obs64.exe'
    if (Test-Path $exe) { return $exe }
    return $null
}

# O .dll fica travado enquanto o OBS está aberto — fecha (e depois reabre) automaticamente.
$obsWasRunning = $false
$obsProcesses = Get-Process -Name 'obs64' -ErrorAction SilentlyContinue

if ($obsProcesses) {
    $obsWasRunning = $true
    Write-Host "==> OBS Studio está aberto, fechando..." -ForegroundColor Cyan

    $obsProcesses | ForEach-Object { $_.CloseMainWindow() | Out-Null }
    $obsProcesses | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue

    $stillRunning = Get-Process -Name 'obs64' -ErrorAction SilentlyContinue
    if ($stillRunning) {
        Write-Host "    Não fechou graciosamente, forçando..." -ForegroundColor Yellow
        $stillRunning | Stop-Process -Force
        Start-Sleep -Milliseconds 500
    }
}

Write-Host "==> Deployando para '$TargetRoot'..." -ForegroundColor Cyan

New-Item -ItemType Directory -Force -Path $TargetBinDir | Out-Null
New-Item -ItemType Directory -Force -Path $TargetLocaleDir | Out-Null

Copy-Item -Path (Join-Path $BuildOutDir 'obs-soundboard.dll') -Destination $TargetBinDir -Force
Copy-Item -Path (Join-Path $BuildOutDir 'obs-soundboard.pdb') -Destination $TargetBinDir -Force -ErrorAction SilentlyContinue
Copy-Item -Path (Join-Path $LocaleSrcDir '*.ini') -Destination $TargetLocaleDir -Force

Write-Host "==> Deploy concluído:" -ForegroundColor Green
Get-ChildItem -Recurse $TargetRoot | ForEach-Object { Write-Host "    $($_.FullName)" }

if ($obsWasRunning -and -not $NoRestart) {
    $obsExe = Get-ObsExePath
    if ($obsExe) {
        Write-Host ""
        Write-Host "==> Reabrindo OBS Studio..." -ForegroundColor Cyan
        Start-Process -FilePath $obsExe -WorkingDirectory (Split-Path $obsExe)
    } else {
        Write-Warning "Não encontrei o obs64.exe pra reabrir automaticamente. Abra o OBS manualmente."
    }
} elseif (-not $obsWasRunning) {
    Write-Host ""
    Write-Host "Abra o OBS Studio para pegar a nova versão." -ForegroundColor Yellow
}
