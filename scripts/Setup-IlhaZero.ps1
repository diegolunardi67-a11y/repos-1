# Ilha Zero — bootstrap do projeto Stride
# Execute no PowerShell. Este script NÃO instala o Stride Launcher; instala a CLI e cria o projeto-base.

$ErrorActionPreference = "Stop"
$projectName = "IlhaZero"

Write-Host "=== ILHA ZERO | Preparando projeto Stride ===" -ForegroundColor Cyan

if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Host "O .NET SDK não foi encontrado. Instale o .NET SDK exigido pela sua versão do Stride e execute novamente." -ForegroundColor Red
    exit 1
}

if (-not (Get-Command stride -ErrorAction SilentlyContinue)) {
    Write-Host "Instalando Stride CLI..."
    dotnet tool install -g Stride.Cli
    if ($LASTEXITCODE -ne 0) { throw "Falha ao instalar Stride CLI." }
}

if (-not (Get-Command stride -ErrorAction SilentlyContinue)) {
    $env:PATH += ";$env:USERPROFILE\.dotnet\tools"
}

if (-not (Get-Command stride -ErrorAction SilentlyContinue)) {
    throw "O comando stride ainda não está no PATH. Feche e abra o PowerShell e execute novamente."
}

if (Test-Path $projectName) {
    throw "A pasta '$projectName' já existe. Renomeie ou mova a pasta antes de executar para evitar sobrescrever arquivos."
}

Write-Host "Instalando/atualizando o SDK do Stride..."
stride sdk install
if ($LASTEXITCODE -ne 0) { throw "Falha ao instalar o SDK do Stride." }

Write-Host "Criando projeto 3D inicial..."
stride new fps -n $projectName
if ($LASTEXITCODE -ne 0) {
    Write-Host "O modelo 'fps' não está disponível nesta instalação. Rode 'stride new list' para ver os modelos disponíveis." -ForegroundColor Yellow
    exit 1
}

Set-Location $projectName
Write-Host "Abrindo o Game Studio..."
stride studio .
Write-Host "Projeto-base criado. A cena ainda precisa ser montada e testada." -ForegroundColor Green
