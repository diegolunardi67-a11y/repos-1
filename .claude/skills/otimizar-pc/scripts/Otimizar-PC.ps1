<#
.SYNOPSIS
    Analisa o PC e remove lixo eletrônico sem tocar nos projetos.
.DESCRIPTION
    Sem parâmetros: só analisa, não altera nada.
    Com -Categorias: SIMULA a limpeza dessas categorias.
    Com -Categorias e -Executar: apaga de verdade e grava um log.
    Compatível com Windows PowerShell 5.1 e PowerShell 7.
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File Otimizar-PC.ps1
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File Otimizar-PC.ps1 -Categorias temp-usuario,relatorios-erro
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File Otimizar-PC.ps1 -Categorias temp-usuario -Executar
#>
[CmdletBinding()]
param(
    # Categorias a limpar (veja os nomes na análise). Vazio = apenas analisar.
    [string[]]$Categorias = @(),
    # Pastas de projeto a proteger. A pasta atual é sempre protegida.
    [string[]]$Projetos = @(),
    # Sem este parâmetro a limpeza é apenas simulada.
    [switch]$Executar,
    # Programas sem uso há pelo menos estes dias entram na lista de candidatos.
    [int]$DiasSemUso = 90
)

$ErrorActionPreference = 'Stop'

# Processos que indicam trabalho em andamento. Nunca são encerrados por este script.
$ProcessosDeProjeto = @(
    'Stride*', 'dotnet', 'MSBuild', 'devenv', 'VBCSCompiler', 'Code', 'rider64', 'Godot*',
    'UnrealEditor*', 'UnrealBuildTool', 'ShaderCompileWorker', 'Unity', 'blender', 'git', 'claude'
)
$MarcadoresDeProjeto = @(
    '.git', '*.sln', '*.slnx', '*.csproj', '*.vcxproj', '*.sdpkg', '*.uproject', 'project.godot',
    'package.json', '*.blend'
)

# ---------------------------------------------------------------- utilidades

function Format-Tamanho([double]$Bytes) {
    if ($Bytes -ge 1GB) { return '{0:N1} GB' -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return '{0:N0} MB' -f ($Bytes / 1MB) }
    return '{0:N0} KB' -f ($Bytes / 1KB)
}

function Write-Titulo([string]$Texto) {
    Write-Host ''
    Write-Host "== $Texto ==" -ForegroundColor Cyan
}

function Get-CaminhoCompleto([string]$Caminho) {
    $sep = [IO.Path]::DirectorySeparatorChar
    return [IO.Path]::GetFullPath($Caminho).TrimEnd('\', '/') + $sep
}

function Test-Contem([string]$Pai, [string]$Filho) {
    # Verdadeiro se $Filho é a própria pasta $Pai ou está dentro dela.
    $p = Get-CaminhoCompleto $Pai
    $f = Get-CaminhoCompleto $Filho
    return $f.StartsWith($p, [StringComparison]::OrdinalIgnoreCase)
}

function Get-PastasEnv([string]$Variavel, [string[]]$Relativas) {
    $base = [Environment]::GetEnvironmentVariable($Variavel)
    if ([string]::IsNullOrWhiteSpace($base)) { return }
    foreach ($r in $Relativas) {
        if ($r) { Join-Path $base $r } else { $base }
    }
}

function Test-Marcador([string]$Nome) {
    foreach ($m in $MarcadoresDeProjeto) { if ($Nome -like $m) { return $true } }
    return $false
}

function Test-RaizSegura([string]$Raiz, [string[]]$Protegidas) {
    # Última barreira contra variável de ambiente errada (ex.: TEMP=C:\).
    $completo = Get-CaminhoCompleto $Raiz
    if ($completo -eq (Get-CaminhoCompleto ([IO.Path]::GetPathRoot($completo)))) { return $false }
    if ((Get-Item -LiteralPath $Raiz -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { return $false }
    foreach ($v in 'USERPROFILE', 'SystemRoot', 'ProgramData', 'LOCALAPPDATA', 'APPDATA', 'ProgramFiles') {
        $p = [Environment]::GetEnvironmentVariable($v)
        if ($p -and (Test-Contem $Raiz $p)) { return $false }
    }
    $perfil = [Environment]::GetEnvironmentVariable('USERPROFILE')
    foreach ($p in $Protegidas) {
        if (Test-Contem $Raiz $p) { return $false }
        # Rodar a partir de C:\ ou da pasta do usuário não transforma tudo em projeto.
        $ehProjeto = -not ($perfil -and (Test-Contem $p $perfil))
        if ($ehProjeto -and (Test-Contem $p $Raiz)) { return $false }
    }
    return $true
}

function Test-EmUso([IO.FileInfo]$Arquivo) {
    # Sem permissão também conta como "em uso": na dúvida, o arquivo fica.
    try {
        $fs = $Arquivo.Open([IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
        $fs.Dispose()
        return $false
    } catch { return $true }
}

function Get-EstadoItem($Item, [datetime]$Limite, [bool]$TestarUso) {
    # O item (arquivo ou pasta inteira) só é limpável se TUDO dentro dele for.
    # Assim nenhuma pasta fica pela metade.
    $bytes = [double]0
    $pilha = New-Object System.Collections.Stack
    $pilha.Push($Item)
    $motivo = $null
    try {
        while ($pilha.Count -gt 0) {
            $atual = $pilha.Pop()
            if ($atual.Attributes -band [IO.FileAttributes]::ReparsePoint) { $motivo = 'atalho para outra pasta'; break }
            if (Test-Marcador $atual.Name) { $motivo = 'parece projeto'; break }
            if ($atual -is [IO.DirectoryInfo]) {
                # A data de pastas também conta: uma pasta vazia recente pode estar em uso.
                if ($atual.CreationTime -gt $Limite) { $motivo = 'recente'; break }
                foreach ($filho in $atual.EnumerateFileSystemInfos()) { $pilha.Push($filho) }
            } else {
                # Arquivo extraído de um zip mantém a data antiga de modificação;
                # a data de criação mostra que ele acabou de chegar.
                if ($atual.LastWriteTime -gt $Limite -or $atual.CreationTime -gt $Limite) { $motivo = 'recente'; break }
                if ($TestarUso -and (Test-EmUso $atual)) { $motivo = 'em uso ou sem permissão'; break }
                $bytes += $atual.Length
            }
        }
    } catch { $motivo = 'em uso ou sem permissão' }
    return [pscustomobject]@{ Caminho = $Item.FullName; Bytes = $bytes; Motivo = $motivo }
}

function Get-ProcessosAtivos([string[]]$Nomes) {
    if (-not $Nomes) { return @() }
    return @(Get-Process -Name $Nomes -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty ProcessName -Unique)
}

# ---------------------------------------------------------------- categorias

function New-Categoria($Id, $Tipo, $Descricao, $Dias, $Raizes, $Bloqueio) {
    return [pscustomobject]@{
        Id = $Id; Tipo = $Tipo; Descricao = $Descricao; Dias = $Dias
        Raizes = @($Raizes | Where-Object { $_ } | Select-Object -Unique); Bloqueio = @($Bloqueio)
    }
}

function Get-CachesChromium([string]$Relativa) {
    $dados = Get-PastasEnv 'LOCALAPPDATA' @($Relativa)
    if (-not $dados -or -not (Test-Path -LiteralPath $dados)) { return }
    Get-ChildItem -LiteralPath $dados -Directory -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' } |
        ForEach-Object { Join-Path (Join-Path $_.FullName 'Cache') 'Cache_Data' }
}

function Get-CachesFirefox {
    $dados = Get-PastasEnv 'LOCALAPPDATA' @('Mozilla\Firefox\Profiles')
    if (-not $dados -or -not (Test-Path -LiteralPath $dados)) { return }
    Get-ChildItem -LiteralPath $dados -Directory -Force -ErrorAction SilentlyContinue |
        ForEach-Object { Join-Path $_.FullName 'cache2' }
}

function Get-Categorias {
    New-Categoria 'temp-usuario' 'seguro' 'Temporários do usuário (+7 dias)' 7 (Get-PastasEnv 'TEMP' @('')) @()
    New-Categoria 'temp-windows' 'seguro' 'Temporários do Windows (+7 dias, pede administrador)' 7 (Get-PastasEnv 'SystemRoot' @('Temp')) @()
    New-Categoria 'relatorios-erro' 'seguro' 'Relatórios de travamento (+7 dias)' 7 @(
        Get-PastasEnv 'LOCALAPPDATA' @('CrashDumps', 'Microsoft\Windows\WER\ReportArchive', 'Microsoft\Windows\WER\ReportQueue')
        Get-PastasEnv 'ProgramData' @('Microsoft\Windows\WER\ReportArchive', 'Microsoft\Windows\WER\ReportQueue')
    ) @()
    New-Categoria 'cache-chrome' 'opcional' 'Cache do Chrome (mantém senhas e histórico)' 0 (Get-CachesChromium 'Google\Chrome\User Data') @('chrome')
    New-Categoria 'cache-edge' 'opcional' 'Cache do Edge (mantém senhas e histórico)' 0 (Get-CachesChromium 'Microsoft\Edge\User Data') @('msedge')
    New-Categoria 'cache-firefox' 'opcional' 'Cache do Firefox (mantém senhas e histórico)' 0 (Get-CachesFirefox) @('firefox')
    New-Categoria 'cache-nuget' 'opcional' 'Cache de downloads do NuGet (não toca nos pacotes instalados)' 0 (Get-PastasEnv 'LOCALAPPDATA' @('NuGet\v3-cache')) @('dotnet', 'MSBuild', 'devenv', 'rider64', 'Stride*', 'nuget')
    New-Categoria 'cache-npm' 'opcional' 'Cache de downloads do npm' 0 (Get-PastasEnv 'LOCALAPPDATA' @('npm-cache\_cacache')) @('node')
    New-Categoria 'cache-pip' 'opcional' 'Cache de downloads do pip' 0 (Get-PastasEnv 'LOCALAPPDATA' @('pip\cache')) @('python*', 'pip*')
    New-Categoria 'lixeira' 'definitivo' 'Lixeira (confira o conteúdo antes)' 0 @() @()
}

function Get-Lixeira {
    # Tamanho via Shell do Windows; $null se indisponível.
    try {
        $itens = @((New-Object -ComObject Shell.Application).Namespace(10).Items())
        $soma = [double]0
        foreach ($i in $itens) { $soma += [double]$i.ExtendedProperty('System.Size') }
        return [pscustomobject]@{ Itens = $itens.Count; Bytes = $soma }
    } catch { return $null }
}

function Measure-Categoria($Categoria, [string[]]$Protegidas, [bool]$TestarUso) {
    $limpaveis = New-Object System.Collections.ArrayList
    $mantidos = New-Object System.Collections.ArrayList
    $avisos = New-Object System.Collections.ArrayList
    if ($Categoria.Dias -gt 0) { $limite = (Get-Date).AddDays(-$Categoria.Dias) } else { $limite = [datetime]::MaxValue }
    foreach ($raiz in $Categoria.Raizes) {
        if (-not (Test-Path -LiteralPath $raiz -PathType Container)) { continue }
        if (-not (Test-RaizSegura $raiz $Protegidas)) {
            [void]$avisos.Add("pasta recusada por segurança: $raiz")
            continue
        }
        try { $itens = @((New-Object IO.DirectoryInfo $raiz).EnumerateFileSystemInfos()) }
        catch { [void]$avisos.Add("sem acesso: $raiz"); continue }
        foreach ($item in $itens) {
            $estado = Get-EstadoItem $item $limite $TestarUso
            if ($estado.Motivo) { [void]$mantidos.Add($estado) } else { [void]$limpaveis.Add($estado) }
        }
    }
    $total = [double]0
    foreach ($l in $limpaveis) { $total += $l.Bytes }
    return [pscustomobject]@{ Limpaveis = $limpaveis; Mantidos = $mantidos; Avisos = $avisos; Bytes = $total }
}

# ---------------------------------------------------------------- análise

function Show-Sistema {
    Write-Titulo 'Sistema'
    try {
        $so = Get-CimInstance Win32_OperatingSystem
        $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
        $total = $so.TotalVisibleMemorySize * 1KB
        $livre = $so.FreePhysicalMemory * 1KB
        $uso = [math]::Round(100 * ($total - $livre) / $total)
        Write-Host ("CPU: {0} (carga {1}%)" -f $cpu.Name.Trim(), $cpu.LoadPercentage)
        Write-Host ("RAM: {0}% em uso, {1} livres de {2}" -f $uso, (Format-Tamanho $livre), (Format-Tamanho $total))
        if ($uso -ge 85) { Write-Host '  [ATENÇÃO] RAM quase cheia: fechar programas ajuda mais que apagar arquivos.' -ForegroundColor Yellow }
        $dias = ((Get-Date) - $so.LastBootUpTime).Days
        Write-Host "Ligado há $dias dia(s)"
        if ($dias -ge 7) { Write-Host '  [ATENÇÃO] Reiniciar o PC deve ajudar.' -ForegroundColor Yellow }
        foreach ($d in Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3') {
            if (-not $d.Size) { continue }
            $pct = [math]::Round(100 * $d.FreeSpace / $d.Size)
            Write-Host ("Disco {0} {1} livres de {2} ({3}%)" -f $d.DeviceID, (Format-Tamanho $d.FreeSpace), (Format-Tamanho $d.Size), $pct)
            if ($pct -lt 15) { Write-Host '  [ATENÇÃO] Menos de 15% livre: um SSD cheio fica lento.' -ForegroundColor Yellow }
        }
    } catch { Write-Host 'Informações do sistema indisponíveis.' }
    if (Get-Command powercfg -ErrorAction SilentlyContinue) {
        try { Write-Host ("Energia: {0}" -f ((powercfg /getactivescheme) -join ' ').Trim()) } catch { Write-Verbose "$_" }
    }
}

function Show-Processos {
    Write-Titulo 'Programas que mais usam RAM agora'
    Get-Process | Group-Object ProcessName | ForEach-Object {
        $nome = $_.Name
        $marca = ''
        foreach ($p in $ProcessosDeProjeto) { if ($nome -like $p) { $marca = 'PROJETO: não fechar' } }
        [pscustomobject]@{
            Programa = $nome; Processos = $_.Count
            Bytes = ($_.Group | Measure-Object WorkingSet64 -Sum).Sum; Obs = $marca
        }
    } | Sort-Object Bytes -Descending | Select-Object -First 12 | ForEach-Object {
        Write-Host ("{0,9}  {1} ({2}) {3}" -f (Format-Tamanho $_.Bytes), $_.Programa, $_.Processos, $_.Obs)
    }
}

function Show-Inicializacao {
    Write-Titulo 'Programas que iniciam com o Windows'
    try {
        foreach ($i in Get-CimInstance Win32_StartupCommand) { Write-Host ("- {0}: {1}" -f $i.Name, $i.Command) }
        Write-Host '(a lista inclui os já desativados no Gerenciador de Tarefas)'
    } catch { Write-Host 'Lista indisponível.' }
}

function ConvertFrom-Rot13([string]$Texto) {
    $sb = New-Object Text.StringBuilder
    foreach ($c in $Texto.ToCharArray()) {
        $n = [int]$c
        if ($n -ge 65 -and $n -le 90) { $n = 65 + (($n - 52) % 26) }
        elseif ($n -ge 97 -and $n -le 122) { $n = 97 + (($n - 84) % 26) }
        [void]$sb.Append([char]$n)
    }
    return $sb.ToString()
}

function ConvertFrom-UserAssist([string]$Nome, $Dados) {
    # O Windows guarda em UserAssist a última abertura de cada programa (nome em ROT13,
    # data FILETIME no byte 60).
    if ($Dados -isnot [byte[]] -or $Dados.Length -lt 68) { return }
    $ft = [BitConverter]::ToInt64($Dados, 60)
    if ($ft -le 0) { return }
    $caminho = ConvertFrom-Rot13 $Nome
    $guias = @{
        '{6D809377-6AF0-444B-8957-A3773F02200E}' = [Environment]::GetEnvironmentVariable('ProgramW6432')
        '{7C5A40EF-A0FB-4BFC-874A-C0F2E0B9FA8E}' = [Environment]::GetEnvironmentVariable('ProgramFiles(x86)')
    }
    foreach ($g in $guias.Keys) {
        if ($guias[$g] -and $caminho.StartsWith($g, [StringComparison]::OrdinalIgnoreCase)) {
            $caminho = $guias[$g] + $caminho.Substring($g.Length)
        }
    }
    return [pscustomobject]@{ Caminho = $caminho; Data = [datetime]::FromFileTime($ft) }
}

function Get-UltimosUsos {
    $raiz = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\UserAssist'
    if (-not (Test-Path $raiz)) { return }
    foreach ($chave in Get-ChildItem $raiz) {
        $count = Join-Path $chave.PSPath 'Count'
        if (-not (Test-Path $count)) { continue }
        $k = Get-Item $count
        foreach ($nome in $k.GetValueNames()) { ConvertFrom-UserAssist $nome $k.GetValue($nome) }
    }
}

function Get-PastaPrograma($App) {
    $pasta = "$($App.InstallLocation)".Trim('"', ' ')
    if (-not $pasta -and $App.DisplayIcon) {
        $icone = ("$($App.DisplayIcon)" -replace ',-?\d+$', '').Trim('"', ' ')
        if ($icone -match '^[A-Za-z]:\\.+\\[^\\]+$') { $pasta = $icone -replace '\\[^\\]+$', '' }
    }
    if ($pasta -notmatch '^[A-Za-z]:\\[^\\]+') { return $null }
    $win = [Environment]::GetEnvironmentVariable('SystemRoot')
    if ($win -and $pasta.StartsWith($win, [StringComparison]::OrdinalIgnoreCase)) { return $null }
    return $pasta.TrimEnd('\') + '\'
}

function Show-ProgramasSemUso([int]$Dias) {
    Write-Titulo "Programas sem uso conhecido há $Dias dias (candidatos, NÃO certeza)"
    $chaves = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    # Componentes de que outros programas, os drivers ou os projetos dependem.
    $essenciais = 'Redistributable|Runtime|\.NET|Windows SDK|Visual Studio|Build Tools|Driver|NVIDIA|Intel|Realtek|AMD|Stride|Godot|Unreal|Epic Games|Blender|\bGit\b|Node\.js|Python|Claude|Update|Defender|Antiv'
    try {
        $apps = @(Get-ItemProperty $chaves -ErrorAction SilentlyContinue | Where-Object {
            $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -and
            -not ($_.PSObject.Properties['SystemComponent'] -and $_.SystemComponent -eq 1) -and
            -not ($_.PSObject.Properties['ParentKeyName'] -and $_.ParentKeyName) -and
            $_.DisplayName -notmatch $essenciais
        })
        if (-not $apps) { Write-Host 'Nenhum candidato (ou lista indisponível).'; return }
        $usos = @(Get-UltimosUsos)
        $rodando = @(Get-Process | Where-Object { $_.Path } | Select-Object -ExpandProperty Path -Unique)
        $lista = foreach ($a in $apps) {
            $pasta = Get-PastaPrograma $a
            $texto = 'sem registro de uso (confirmar)'
            if ($pasta) {
                if ($rodando | Where-Object { $_.StartsWith($pasta, [StringComparison]::OrdinalIgnoreCase) }) { continue }
                $u = $usos | Where-Object { $_.Caminho.StartsWith($pasta, [StringComparison]::OrdinalIgnoreCase) } |
                    Sort-Object Data -Descending | Select-Object -First 1
                if ($u) {
                    if ($u.Data -gt (Get-Date).AddDays(-$Dias)) { continue }
                    $texto = 'último uso em {0:dd/MM/yyyy}' -f $u.Data
                }
            }
            [pscustomobject]@{ Nome = $a.DisplayName; Bytes = [double]$a.EstimatedSize * 1KB; Uso = $texto }
        }
        $lista | Sort-Object Nome -Unique | Sort-Object Bytes -Descending | Select-Object -First 25 | ForEach-Object {
            Write-Host ("{0,9}  {1} - {2}" -f (Format-Tamanho $_.Bytes), $_.Nome, $_.Uso)
        }
    } catch { Write-Host "Lista indisponível: $($_.Exception.Message)" }
}

function Show-DownloadsAntigos {
    $perfil = [Environment]::GetEnvironmentVariable('USERPROFILE')
    if (-not $perfil) { return }
    $pasta = Join-Path $perfil 'Downloads'
    if (-not (Test-Path -LiteralPath $pasta)) { return }
    Write-Titulo 'Downloads grandes e antigos (+100 MB, +90 dias) - só o usuário decide'
    $limite = (Get-Date).AddDays(-90)
    $achados = @(Get-ChildItem -LiteralPath $pasta -File -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Length -gt 100MB -and $_.CreationTime -lt $limite -and $_.LastWriteTime -lt $limite } |
        Sort-Object Length -Descending | Select-Object -First 15)
    if (-not $achados) { Write-Host 'Nenhum.' }
    foreach ($a in $achados) { Write-Host ("{0,9}  {1}" -f (Format-Tamanho $a.Length), $a.Name) }
}

function Show-Categorias([string[]]$Protegidas) {
    Write-Titulo 'Lixo que este script sabe limpar'
    foreach ($c in Get-Categorias) {
        $obs = ''
        if ($c.Id -eq 'lixeira') {
            $l = Get-Lixeira
            if ($l) { $tam = Format-Tamanho $l.Bytes; $obs = "$($l.Itens) item(ns)" } else { $tam = '?' }
        } else {
            $m = Measure-Categoria $c $Protegidas $false
            $tam = Format-Tamanho $m.Bytes
            $obs = @($m.Avisos) -join '; '
        }
        $ativos = Get-ProcessosAtivos $c.Bloqueio
        if ($ativos) { $obs = "BLOQUEADA agora: aberto $($ativos -join ', '). $obs" }
        Write-Host ("{0,9}  {1,-16} [{2}] {3} {4}" -f $tam, $c.Id, $c.Tipo, $c.Descricao, $obs)
    }
}

# ---------------------------------------------------------------- limpeza

function Invoke-Limpeza([string[]]$Ids, [string[]]$Protegidas, [bool]$Apagar) {
    $todas = @(Get-Categorias)
    $invalidas = @($Ids | Where-Object { $todas.Id -notcontains $_ })
    if ($invalidas) {
        Write-Host "Categoria desconhecida: $($invalidas -join ', '). Nada foi apagado." -ForegroundColor Red
        Write-Host "Válidas: $($todas.Id -join ', ')"
        exit 2
    }
    if ($Apagar) { Write-Titulo 'Limpando' } else { Write-Titulo 'SIMULAÇÃO (nada será apagado)' }
    $log = New-Object System.Collections.ArrayList
    $geral = [double]0
    foreach ($c in $todas | Where-Object { $Ids -contains $_.Id }) {
        $ativos = Get-ProcessosAtivos $c.Bloqueio
        if ($ativos) {
            Write-Host "$($c.Id): PULADA, está aberto: $($ativos -join ', ')" -ForegroundColor Yellow
            continue
        }
        if ($c.Id -eq 'lixeira') {
            $l = Get-Lixeira
            if (-not $l) { Write-Host 'lixeira: indisponível'; continue }
            if ($Apagar -and $l.Itens -gt 0) {
                try { Clear-RecycleBin -Force -ErrorAction Stop }
                catch { Write-Host "lixeira: falhou ($($_.Exception.Message))" -ForegroundColor Yellow; continue }
                [void]$log.Add("lixeira`t$($l.Itens) itens")
            }
            $geral += $l.Bytes
            Write-Host "lixeira: $(Format-Tamanho $l.Bytes) em $($l.Itens) item(ns)"
            continue
        }
        $m = Measure-Categoria $c $Protegidas $true
        foreach ($a in $m.Avisos) { Write-Host "$($c.Id): $a" -ForegroundColor Yellow }
        $bytes = [double]0; $ok = 0; $falhas = 0
        foreach ($i in $m.Limpaveis) {
            if ($Apagar) {
                try {
                    Remove-Item -LiteralPath $i.Caminho -Recurse -Force -ErrorAction Stop
                    [void]$log.Add("$($c.Id)`t$($i.Caminho)")
                } catch {
                    $falhas++
                    [void]$log.Add("$($c.Id)`tFALHOU`t$($i.Caminho)`t$($_.Exception.Message)")
                    continue
                }
            }
            $ok++; $bytes += $i.Bytes
        }
        $geral += $bytes
        Write-Host ("{0}: {1} em {2} item(ns); {3} mantido(s); {4} falha(s)" -f $c.Id, (Format-Tamanho $bytes), $ok, $m.Mantidos.Count, $falhas)
        foreach ($g in $m.Mantidos | Group-Object Motivo) { Write-Host "    mantidos por '$($g.Name)': $($g.Count)" }
    }
    Write-Host ''
    if (-not $Apagar) {
        Write-Host "Seriam liberados: $(Format-Tamanho $geral). Para apagar, repita com -Executar."
        return
    }
    Write-Host "Liberados: $(Format-Tamanho $geral)" -ForegroundColor Green
    if ($log.Count -gt 0) {
        $pastaLog = Get-PastasEnv 'LOCALAPPDATA' @('OtimizarPC\logs')
        if (-not $pastaLog) { return }
        [void](New-Item -ItemType Directory -Path $pastaLog -Force)
        $arquivo = Join-Path $pastaLog ('limpeza-{0:yyyyMMdd-HHmmss}.txt' -f (Get-Date))
        $log | Out-File -LiteralPath $arquivo -Encoding UTF8
        Write-Host "Log: $arquivo"
    }
}

# ---------------------------------------------------------------- principal

if ($MyInvocation.InvocationName -eq '.') { return }   # carregado só para testes

try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { Write-Verbose "$_" }
# Prioridade baixa: a análise cede a CPU para o motor, o compilador e o jogo.
try { (Get-Process -Id $PID).PriorityClass = 'BelowNormal' } catch { Write-Verbose "$_" }

# "powershell -File" entrega "a,b" como um único texto.
$ids = @($Categorias | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$protegidas = @((Get-Location).ProviderPath) + @($Projetos | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($p in $protegidas) {
    if (-not (Test-Path -LiteralPath $p -PathType Container)) {
        Write-Host "Pasta de projeto não encontrada: $p. Nada foi feito." -ForegroundColor Red
        exit 2
    }
}
$protegidas = @($protegidas | ForEach-Object { (Resolve-Path -LiteralPath $_).ProviderPath })

if ($Executar -and -not $ids) {
    Write-Host 'Use -Executar junto com -Categorias. Nada foi apagado.' -ForegroundColor Red
    exit 2
}

$trabalhando = Get-ProcessosAtivos $ProcessosDeProjeto
if ($trabalhando) { Write-Host "Projeto em andamento: $($trabalhando -join ', '). Esses programas não serão tocados." -ForegroundColor Green }

if ($ids) {
    Invoke-Limpeza $ids $protegidas ([bool]$Executar)
} else {
    Show-Sistema
    Show-Processos
    Show-Inicializacao
    Show-Categorias $protegidas
    Show-ProgramasSemUso $DiasSemUso
    Show-DownloadsAntigos
    Write-Host ''
    Write-Host 'Análise concluída. Nada foi alterado.' -ForegroundColor Green
}
