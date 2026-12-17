# my_claude_config: instalador para Windows (PowerShell 5.1+ ou PowerShell 7).
# Recria o Claude Code configurado: ai-memory, graphify, modo Deus (kit-orquestrador),
# skills, Superpowers (desativado), statusline e telemetria desligada.
#
#   pwsh -File .\install.ps1 -DryRun            # mostra o que faria, não escreve nada
#   pwsh -File .\install.ps1 -Only settings     # roda só um módulo
#   pwsh -File .\install.ps1 -Skip ai-memory    # pula módulos
#   pwsh -File .\install.ps1 -Yes               # sem perguntas
#
# Espelha install.sh (módulos 10 a 80). Pins iguais aos de modules/*.sh; tests/run.ps1 confere.
# O kit de modo Deus é bash: precisa de Git Bash no PATH. A statusline é bash: precisa de jq e Git Bash.
# Nada de sistema é instalado automaticamente: o módulo prereqs só mostra o comando (winget).

param(
  [switch]$DryRun,
  [switch]$Yes,
  [string[]]$Only = @(),
  [string[]]$Skip = @()
)
$ErrorActionPreference = 'Stop'

# ---------- pins (mesmos valores de modules/20-ai-memory.sh e modules/70-statusline.sh) ----------
$AiMemoryRepo = 'https://github.com/akitaonrails/ai-memory.git'
$AiMemoryRev  = if ($env:AI_MEMORY_REV) { $env:AI_MEMORY_REV } else { '032ec2fc0394bc8f6553868d136c12c45ceff3bf' }
$SlRepo = 'https://github.com/paulopreto/claude_statusline.git'
$SlRev  = if ($env:SL_REV) { $env:SL_REV } else { '943d502f5b64ceb916407dd2d60f64f8b56a2f20fd007e4ee11bfcf36dc1d2f1' }
$GraphifyVersion = '0.9.93'

$RepoDir   = $PSScriptRoot
$ClaudeDir = Join-Path $HOME '.claude'
$Stamp     = Get-Date -Format 'yyyyMMdd-HHmmss'
$IsWin     = ($env:OS -eq 'Windows_NT')
$Exe       = if ($IsWin) { '.exe' } else { '' }
$Aim       = Join-Path $HOME ('.cargo\bin\ai-memory' + $Exe)
if (-not $IsWin) { $Aim = Join-Path $HOME '.cargo/bin/ai-memory' }

$Modules = @('prereqs','ai-memory','graphify','kit','skills','plugins','statusline','settings')

function Say($m)  { Write-Host "==> $m" }
function Warn2($m) { Write-Host "AVISO: $m" -ForegroundColor Yellow }
function Fail($m)  { Write-Host "ERRO: $m" -ForegroundColor Red; $script:Failed = $true }

$script:Failed = $false

function Should-Run($name) {
  if ($Only.Count -gt 0 -and -not ($Only -contains $name)) { return $false }
  if ($Skip -contains $name) { return $false }
  return $true
}

function Confirm-Step($question) {
  if ($Yes -or $DryRun) { return $true }
  if ([Console]::IsInputRedirected) { Warn2 "sem terminal interativo: pulei '$question' (use -Yes)"; return $false }
  $r = Read-Host "$question [s/N]"
  return ($r -match '^[sSyY]')
}

# Executa um comando nativo; em -DryRun só mostra.
function Run-Native($desc, $exe, [string[]]$argv, $env = @{}) {
  if ($DryRun) { Write-Host "  [dry-run] ${desc}: $exe $($argv -join ' ')"; return $true }
  $saved = @{}
  foreach ($k in $env.Keys) { $saved[$k] = [Environment]::GetEnvironmentVariable($k); [Environment]::SetEnvironmentVariable($k, $env[$k]) }
  try {
    & $exe @argv
    $ok = ($LASTEXITCODE -eq 0)
  } catch { $ok = $false }
  finally { foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) } }
  if (-not $ok) { Fail "$desc falhou ($exe $($argv -join ' '))" }
  return $ok
}

function Backup-File($path) {
  if (Test-Path $path) {
    $b = "$path.bak-$Stamp"
    if (-not $DryRun) { Copy-Item $path $b }
    Say "backup: $b"
  }
}

function Test-Cmd($name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }

function Read-Data-Lines($file) {
  if (-not (Test-Path $file)) { return @() }
  return Get-Content $file | Where-Object { $_.Trim() -ne '' -and -not $_.TrimStart().StartsWith('#') }
}

# ---------- 10 prereqs ----------
function Run-Prereqs {
  Say 'prereqs'
  $hints = [ordered]@{
    'git'    = 'winget install -e --id Git.Git   (inclui Git Bash)'
    'node'   = 'winget install -e --id OpenJS.NodeJS.LTS'
    'uv'     = 'winget install -e --id astral-sh.uv'
    'cargo'  = 'winget install -e --id Rustlang.Rustup'
    'jq'     = 'winget install -e --id jqlang.jq'
    'bash'   = 'instale o Git for Windows (Git Bash) e ponha bash no PATH'
    'claude' = 'npm install -g @anthropic-ai/claude-code'
  }
  $falta = @()
  foreach ($c in $hints.Keys) {
    if (Test-Cmd $c) { Write-Host "  ok: $c" } else { $falta += $c; Write-Host "  FALTA: $c  ->  $($hints[$c])" }
  }
  if ($falta.Count -gt 0) { Warn2 'instale o que falta, abra um terminal novo e rode de novo. Nada foi instalado automaticamente.' }
  return ($falta.Count -eq 0)
}

# ---------- 20 ai-memory ----------
function Run-AiMemory {
  Say 'ai-memory'
  if (-not $AiMemoryRev) { Fail 'AI_MEMORY_REV vazia: recusando instalar sem revisão fixada'; return }
  if (-not (Test-Cmd cargo)) { Fail 'cargo ausente (instale Rustup)'; return }
  if (-not (Confirm-Step 'Instalar ai-memory (cargo), inicializar e configurar hooks/MCP/instruções?')) { return }

  if (-not (Run-Native 'cargo install' 'cargo' @('install','--git',$AiMemoryRepo,'--rev',$AiMemoryRev,'--locked','ai-memory-cli'))) { return }
  # Sem --force: não sobrescreve config.toml existente (preserva o pepper de autenticação da máquina).
  Run-Native 'ai-memory init' $Aim @('init') | Out-Null
  Warn2 'Windows: o serviço do ai-memory não é criado automaticamente. Suba o servidor com: ai-memory serve --transport http'
  Run-Native 'hooks claude-code' $Aim @('install-hooks','--agent','claude-code','--apply') | Out-Null
  Run-Native 'MCP claude-code' $Aim @('install-mcp','--client','claude-code','--apply') | Out-Null
  $instr = Join-Path $ClaudeDir 'CLAUDE.md'
  Backup-File $instr
  Run-Native 'instruções ai-memory (CLAUDE.md global)' $Aim @('install-instructions','--target',$instr) | Out-Null
}

# ---------- 30 graphify ----------
function Run-Graphify {
  Say 'graphify'
  if (-not (Test-Cmd uv)) { Fail 'uv ausente (winget install -e --id astral-sh.uv)'; return }
  if (-not (Confirm-Step "Instalar graphify $GraphifyVersion (uv tool) e a skill do Claude?")) { return }
  if (-not (Run-Native 'uv tool graphify' 'uv' @('tool','install',"graphifyy==$GraphifyVersion"))) { return }
  Run-Native 'graphify install' 'graphify' @('install','--platform','claude') | Out-Null
}

# ---------- 40 kit de modo Deus (bash) ----------
function Run-Kit {
  Say 'kit-orquestrador (modo Deus)'
  $kit = Join-Path $RepoDir 'kit-orquestrador'
  if (-not (Test-Path (Join-Path $kit 'instalar.sh'))) { Fail 'kit-orquestrador/instalar.sh ausente no repositório'; return }
  if (-not (Test-Cmd bash)) { Fail 'bash ausente: o kit é bash. Instale Git for Windows e rode de novo'; return }
  if (-not (Confirm-Step 'Instalar o kit (orq, agentes, auto-improve) com cópias?')) { return }
  Push-Location $kit
  try { Run-Native 'kit instalar.sh --copiar' 'bash' @('instalar.sh','--copiar') | Out-Null } finally { Pop-Location }
}

# ---------- 50 skills ----------
function Run-Skills {
  Say 'skills (npx skills add)'
  if (-not (Test-Cmd npx)) { Fail 'npx ausente (instale Node LTS)'; return }
  $file = Join-Path $RepoDir 'skills.txt'
  $linhas = Read-Data-Lines $file
  if ($linhas.Count -eq 0) { Warn2 'skills.txt vazio'; return }
  if (-not (Confirm-Step 'Instalar as skills de skills.txt (global, claude-code)?')) { return }
  foreach ($l in $linhas) {
    $p = $l.Split('|') | ForEach-Object { $_.Trim() }
    $origem = $p[0]; $skill = $p[1]; $commit = if ($p.Count -ge 3) { $p[2] } else { '' }
    if (-not $commit) { Warn2 "skill '$skill' ($origem): commit vazio em skills.txt (revisão não registrada)" }
    Run-Native "skill $skill" 'npx' @('--yes','skills','add',$origem,'--skill',$skill,'-g','-a','claude-code','-y') `
      @{ DO_NOT_TRACK = '1'; DISABLE_TELEMETRY = '1' } | Out-Null
  }
}

# ---------- 60 plugins ----------
function Run-Plugins {
  Say 'plugins'
  if (-not (Test-Cmd claude)) { Fail 'claude ausente'; return }
  $file = Join-Path $RepoDir 'plugins.txt'
  $linhas = Read-Data-Lines $file
  if (-not (Confirm-Step 'Instalar os plugins de plugins.txt (escopo user)?')) { return }
  foreach ($l in $linhas) {
    $p = $l.Split('|') | ForEach-Object { $_.Trim() }
    $plugin = $p[0]; $estado = $p[1]
    Run-Native "plugin $plugin" 'claude' @('plugin','install',$plugin,'--scope','user') | Out-Null
    if ($estado -eq 'disabled') {
      Run-Native "desativar $plugin" 'claude' @('plugin','disable',$plugin,'--scope','user') | Out-Null
    }
  }
}

# ---------- 70 statusline (revisão fixada; copia statusline.sh e ajusta settings) ----------
function Run-Statusline {
  Say 'statusline'
  if (-not $SlRev) { Fail 'SL_REV vazia: recusando instalar sem revisão fixada'; return }
  if (-not (Test-Cmd git)) { Fail 'git ausente'; return }
  if (-not (Test-Cmd jq)) { Warn2 'jq ausente: a statusline precisa dele (winget install -e --id jqlang.jq)' }
  if (-not (Confirm-Step "Instalar a statusline (claude_statusline @ $SlRev)?")) { return }

  $cache = Join-Path $HOME '.cache\vaila-claude-config\claude_statusline'
  if ($DryRun) { Write-Host "  [dry-run] clonar/atualizar $SlRepo, checkout $SlRev, copiar statusline.sh para $ClaudeDir"; return }
  if (-not (Test-Path (Join-Path $cache '.git'))) {
    New-Item -ItemType Directory -Force -Path (Split-Path $cache) | Out-Null
    if (-not (Run-Native 'clone statusline' 'git' @('clone','--quiet',$SlRepo,$cache))) { return }
  }
  if (-not (Run-Native 'fetch statusline' 'git' @('-C',$cache,'fetch','--quiet','origin'))) { return }
  if (-not (Run-Native 'checkout statusline' 'git' @('-C',$cache,'checkout','--quiet','--detach',$SlRev))) { return }

  $src = Join-Path $cache 'statusline.sh'
  if (-not (Test-Path $src)) { Fail "statusline.sh ausente na revisão $SlRev"; return }
  New-Item -ItemType Directory -Force -Path $ClaudeDir | Out-Null
  $dst = Join-Path $ClaudeDir 'statusline.sh'
  Backup-File $dst
  Copy-Item $src $dst -Force
  Say "statusline instalada em $dst"

  $settings = Join-Path $ClaudeDir 'settings.json'
  $j = Read-Json-Object $settings
  $cmd = 'bash "' + ($dst -replace '\\','/') + '"'
  $sl = [pscustomobject]@{ type = 'command'; command = $cmd; refreshInterval = 2 }
  if ($j.PSObject.Properties['statusLine']) { $j.statusLine = $sl } else { $j | Add-Member -NotePropertyName statusLine -NotePropertyValue $sl }
  Write-Json-Object $settings $j
}

# ---------- 80 settings (mescla só enabledPlugins e env; o resto é preservado) ----------
function Read-Json-Object($path) {
  if (-not (Test-Path $path)) { return [pscustomobject]@{} }
  $raw = Get-Content $path -Raw
  if (-not $raw.Trim()) { return [pscustomobject]@{} }
  try { $o = $raw | ConvertFrom-Json } catch { throw "$path não é JSON válido; abortado sem tocar no arquivo" }
  if ($o -isnot [pscustomobject]) { throw "$path não é um objeto JSON; abortado sem tocar no arquivo" }
  return $o
}

function Merge-Map($target, $base) {
  # Cria ou atualiza chave a chave dentro de um objeto (enabledPlugins ou env).
  if (-not $target) { $target = [pscustomobject]@{} }
  foreach ($p in $base.PSObject.Properties) {
    if ($target.PSObject.Properties[$p.Name]) { $target.($p.Name) = $p.Value }
    else { $target | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value }
  }
  return $target
}

function Write-Json-Object($path, $obj) {
  $tmp = "$path.tmp"
  $json = $obj | ConvertTo-Json -Depth 30
  [System.IO.File]::WriteAllText($tmp, $json + "`n", (New-Object System.Text.UTF8Encoding($false)))
  $null = Read-Json-Object $tmp   # valida antes de trocar
  Move-Item -Force $tmp $path
}

function Run-Settings {
  Say 'settings (mesclar config/settings.base.json)'
  $base = Join-Path $RepoDir 'config\settings.base.json'
  if (-not (Test-Path $base)) { Fail "base ausente: $base"; return }
  $baseObj = Get-Content $base -Raw | ConvertFrom-Json
  $settings = Join-Path $ClaudeDir 'settings.json'
  if (-not (Confirm-Step "Mesclar enabledPlugins e env em $settings?")) { return }
  if ($DryRun) { Write-Host "  [dry-run] mesclaria enabledPlugins e env em $settings (backup antes)"; return }

  New-Item -ItemType Directory -Force -Path $ClaudeDir | Out-Null
  $j = Read-Json-Object $settings
  if ($baseObj.PSObject.Properties['enabledPlugins']) {
    $cur = if ($j.PSObject.Properties['enabledPlugins']) { $j.enabledPlugins } else { $null }
    $new = Merge-Map $cur $baseObj.enabledPlugins
    if ($j.PSObject.Properties['enabledPlugins']) { $j.enabledPlugins = $new } else { $j | Add-Member -NotePropertyName enabledPlugins -NotePropertyValue $new }
  }
  if ($baseObj.PSObject.Properties['env']) {
    $cur = if ($j.PSObject.Properties['env']) { $j.env } else { $null }
    $new = Merge-Map $cur $baseObj.env
    if ($j.PSObject.Properties['env']) { $j.env = $new } else { $j | Add-Member -NotePropertyName env -NotePropertyValue $new }
  }
  Backup-File $settings
  Write-Json-Object $settings $j
  Say "mesclado: $settings"
}

# ---------- execução ----------
$dispatch = @{
  'prereqs'    = { Run-Prereqs | Out-Null }
  'ai-memory'  = { Run-AiMemory }
  'graphify'   = { Run-Graphify }
  'kit'        = { Run-Kit }
  'skills'     = { Run-Skills }
  'plugins'    = { Run-Plugins }
  'statusline' = { Run-Statusline }
  'settings'   = { Run-Settings }
}

foreach ($m in $Modules) {
  if (-not (Should-Run $m)) { continue }
  & $dispatch[$m]
}

Say $(if ($script:Failed) { 'concluído com erros (veja acima)' } else { 'concluído' })
if ($script:Failed) { exit 1 }
exit 0
