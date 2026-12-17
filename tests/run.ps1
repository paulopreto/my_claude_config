# Testes do instalador Windows (install.ps1). Não toca no HOME real: usa um HOME temporário.
# Uso: pwsh -File tests/run.ps1
$ErrorActionPreference = 'Continue'
$Repo = Split-Path -Parent $PSScriptRoot
$Installer = Join-Path $Repo 'install.ps1'
$Fail = 0
function Ok($n)  { Write-Host "PASS $n" }
function Ko($n,$d) { Write-Host "FAIL $n — $d"; $script:Fail++ }
function Tmp { $p = Join-Path ([IO.Path]::GetTempPath()) ('mcc-test-' + [guid]::NewGuid().ToString('N')); New-Item -ItemType Directory -Path $p | Out-Null; $p }

# 1. sintaxe
$errs = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($Installer, [ref]$null, [ref]$errs)
if ($errs.Count -eq 0) { Ok 'sintaxe install.ps1' } else { Ko 'sintaxe install.ps1' $errs[0].Message }

# 2. pins iguais aos módulos bash
$bashAim = (Select-String -Path (Join-Path $Repo 'modules/20-ai-memory.sh') -Pattern '^AI_MEMORY_REV=').Line
$bashSl  = (Select-String -Path (Join-Path $Repo 'modules/70-statusline.sh') -Pattern '^SL_REV=').Line
$psText  = Get-Content $Installer -Raw
$aim = [regex]::Match($bashAim, '[0-9a-f]{40}').Value
$sl  = [regex]::Match($bashSl,  '[0-9a-f]{40}').Value
if ($aim -and $psText.Contains($aim)) { Ok 'pin ai-memory igual ao bash' } else { Ko 'pin ai-memory' "bash=$aim" }
if ($sl  -and $psText.Contains($sl))  { Ok 'pin statusline igual ao bash' } else { Ko 'pin statusline' "bash=$sl" }

# 3. dry-run não escreve nada no HOME temporário
$h = Tmp
$env:HOME = $h; $env:USERPROFILE = $h
& pwsh -NoProfile -File $Installer -DryRun -Yes *> $null
$rc = $LASTEXITCODE
$n = (Get-ChildItem $h -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '[\\/]\.cache[\\/]powershell' }).Count
if ($rc -eq 0 -and $n -eq 0) { Ok 'dry-run sem escrita e rc=0' } else { Ko 'dry-run' "rc=$rc arquivos=$n" }

# 4. mesclagem do settings preserva o que é do usuário
$h2 = Tmp
New-Item -ItemType Directory -Path (Join-Path $h2 '.claude') | Out-Null
$src = @'
{"model":"haiku","advisorModel":"opus","statusLine":{"type":"command","command":"bash /x","refreshInterval":2},
 "hooks":{"Stop":[{"hooks":[{"type":"command","command":"echo hi"}]}]},"enabledPlugins":{"outro@mkt":true},"env":{"MEU":"1"}}
'@
Set-Content -Path (Join-Path $h2 '.claude/settings.json') -Value $src -Encoding UTF8
$env:HOME = $h2; $env:USERPROFILE = $h2
& pwsh -NoProfile -File $Installer -Only settings -Yes *> $null
$out = Get-Content (Join-Path $h2 '.claude/settings.json') -Raw | ConvertFrom-Json
$okKeep = ($out.model -eq 'haiku') -and ($out.advisorModel -eq 'opus') -and ($out.statusLine.command -eq 'bash /x') -and ($out.hooks.Stop.Count -eq 1) -and ($out.enabledPlugins.'outro@mkt' -eq $true) -and ($out.env.MEU -eq '1')
$okNew  = ($out.enabledPlugins.'superpowers@claude-plugins-official' -eq $false) -and ($out.env.DO_NOT_TRACK -eq '1')
if ($okKeep) { Ok 'settings preserva chaves do usuário' } else { Ko 'settings preserva' ($out | ConvertTo-Json -Compress) }
if ($okNew)  { Ok 'settings aplica base (superpowers off, telemetria)' } else { Ko 'settings base' ($out | ConvertTo-Json -Compress) }

# 5. JSON inválido é recusado sem tocar no arquivo
$h3 = Tmp
New-Item -ItemType Directory -Path (Join-Path $h3 '.claude') | Out-Null
Set-Content -Path (Join-Path $h3 '.claude/settings.json') -Value '{ quebrado' -Encoding UTF8
$env:HOME = $h3; $env:USERPROFILE = $h3
& pwsh -NoProfile -File $Installer -Only settings -Yes *> $null
$rc3 = $LASTEXITCODE
$still = (Get-Content (Join-Path $h3 '.claude/settings.json') -Raw).Trim()
if ($rc3 -ne 0 -and $still -eq '{ quebrado') { Ok 'JSON inválido recusado sem alterar' } else { Ko 'JSON inválido' "rc=$rc3" }

Write-Host ("RESUMO tests.ps1: " + ($(if ($Fail -eq 0) { 'todos passaram' } else { "$Fail FAIL" })))
exit $(if ($Fail -eq 0) { 0 } else { 1 })
