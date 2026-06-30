<#
.SYNOPSIS
  Consult the local Codex (GPT) CLI non-interactively and print its answer.
.DESCRIPTION
  Wraps `codex exec` for safe, headless consultation. The prompt is written to a
  temp file and redirected into codex as STDIN (an OS-level handle that reaches
  EOF on its own), invoked through `cmd.exe /c` so it works regardless of the
  caller's shell. This prevents codex from blocking on stdin (the npm codex.ps1
  shim otherwise inherits an open stdin and hangs). Runs read-only, no approval
  prompts, ephemeral session. Output is read as UTF-8 (Korean-safe) and only
  Codex's final message is printed to stdout.
.EXAMPLE
  .\codex-consult.ps1 -Prompt "Critique the logic and structure of this outline: ..."
.EXAMPLE
  .\codex-consult.ps1 -Prompt "..." -Model gpt-5.5
#>
param(
  [Parameter(Mandatory = $true, Position = 0)]
  [string]$Prompt,
  [string]$Model
)

$ErrorActionPreference = "Stop"

$base = Join-Path $env:TEMP ("codex-consult-" + [System.Guid]::NewGuid().ToString("N"))
$ans = "$base.out"   # codex final message (-o)
$in  = "$base.in"    # prompt, fed via stdin
$log = "$base.log"   # codex stdout
$err = "$base.err"   # codex stderr

# Write prompt as UTF-8 without BOM (Korean-safe); codex reads it from stdin.
[System.IO.File]::WriteAllText($in, $Prompt, (New-Object System.Text.UTF8Encoding($false)))

# No positional prompt: codex takes instructions from the redirected stdin file.
$cargs = @("/c", "codex", "exec", "--skip-git-repo-check", "-s", "read-only", "-c", "approval_policy=never", "--ephemeral", "-o", $ans)
if ($Model) { $cargs += @("-m", $Model) }

try {
  $p = Start-Process -FilePath "cmd.exe" -ArgumentList $cargs -NoNewWindow -Wait -PassThru `
    -RedirectStandardInput $in -RedirectStandardOutput $log -RedirectStandardError $err
  if (Test-Path $ans) {
    [System.IO.File]::ReadAllText($ans, [System.Text.Encoding]::UTF8)
  }
  else {
    $detail = ((Get-Content $err -Raw -ErrorAction SilentlyContinue), (Get-Content $log -Raw -ErrorAction SilentlyContinue)) -join "`n"
    Write-Error "codex returned no answer (exit $($p.ExitCode)).`n--- codex output ---`n$detail"
    exit 1
  }
}
finally {
  Remove-Item $ans, $in, $log, $err -Force -ErrorAction SilentlyContinue
}
